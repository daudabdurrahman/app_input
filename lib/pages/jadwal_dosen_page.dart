import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'presensi_page.dart';

class JadwalDosenPage extends StatefulWidget {
  final String dosenId;

  const JadwalDosenPage({super.key, required this.dosenId});

  @override
  State<JadwalDosenPage> createState() => _JadwalDosenPageState();
}

class _JadwalDosenPageState extends State<JadwalDosenPage> {
  List data = [];

  Map<int, List> riwayat = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future getData() async {
    setState(() {
      loading = true;
    });

    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_jadwal_dosen.php?dosen_id=${widget.dosenId}",
      ),
    );

    data = jsonDecode(response.body);

    for (var item in data) {
      await getRiwayat(int.parse(item["id"].toString()));
    }

    setState(() {
      loading = false;
    });
  }

  Future getRiwayat(int jadwalId) async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_riwayat_sesi.php?jadwal_id=$jadwalId",
      ),
    );

    riwayat[jadwalId] = jsonDecode(response.body);
  }

  Future mulaiSesi(int index) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/mulai_sesi.php"),
      body: {"jadwal_id": data[index]["id"].toString()},
    );

    final hasil = jsonDecode(response.body);

    if (hasil["success"] == false) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(hasil["message"])));
      return;
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PresensiPage(
          perkuliahanId: int.parse(hasil["perkuliahan_id"].toString()),
          jadwalId: int.parse(data[index]["id"].toString()),
          mkId: int.parse(data[index]["mk_id"].toString()),
        ),
      ),
    ).then((value) {
      if (value == true) {
        getData();
      }
    });
  }

  Future akhiriSesi(int perkuliahanId) async {
    await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/akhiri_sesi.php"),
      body: {"perkuliahan_id": perkuliahanId.toString()},
    );

    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Jadwal Mengajar",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        actions: [
          const Row(
            children: [
              Icon(Icons.circle, color: Colors.green, size: 12),
              SizedBox(width: 5),
              Text(
                "Online",
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              SizedBox(width: 10),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await getData();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];
                  final status = item["status"]?.toString() ?? "";
                  final berlangsung = status == "berlangsung";

                  return Card(
                    elevation: 5,
                    margin: const EdgeInsets.only(bottom: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["nama_mk"],
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text("Kode MK : ${item["kode_mk"]}"),
                          Text("Semester : ${item["semester"]}"),
                          Text("Hari : ${item["hari"]}"),
                          Text(
                            "Jam : ${item["jam_mulai"]} - ${item["jam_selesai"]}",
                          ),
                          Text("Ruangan : ${item["ruangan"]}"),

                          const SizedBox(height: 15),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: berlangsung
                                  ? Colors.green.shade100
                                  : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  berlangsung
                                      ? Icons.play_circle
                                      : Icons.stop_circle,
                                  color: berlangsung
                                      ? Colors.green
                                      : Colors.grey,
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  berlangsung
                                      ? "🟢 Sedang Berlangsung"
                                      : "Belum Ada Kelas",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text("Mulai Sesi"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: berlangsung
                                      ? null
                                      : () {
                                          mulaiSesi(index);
                                        },
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.stop),
                                  label: const Text("Akhiri Sesi"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: berlangsung
                                      ? () {
                                          akhiriSesi(
                                            int.parse(
                                              item["perkuliahan_id"].toString(),
                                            ),
                                          );
                                        }
                                      : null,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 10),
                          const Text(
                            "Riwayat Sesi",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(16, (i) {
                              final sesi = i + 1;

                              bool sudahAda = false;

                              if (riwayat.containsKey(
                                int.parse(item["id"].toString()),
                              )) {
                                sudahAda =
                                    riwayat[int.parse(item["id"].toString())]!
                                        .any(
                                          (e) =>
                                              e["sesi_ke"].toString() ==
                                              sesi.toString(),
                                        );
                              }

                              return InkWell(
                                onTap: () {
                                  if (!sudahAda) return;

                                  final detail =
                                      riwayat[int.parse(item["id"].toString())]!
                                          .firstWhere(
                                            (e) =>
                                                e["sesi_ke"].toString() ==
                                                sesi.toString(),
                                          );

                                  showDialog(
                                    context: context,
                                    builder: (_) {
                                      return AlertDialog(
                                        title: Text("Sesi $sesi"),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Tanggal : ${detail["tanggal"]}",
                                            ),

                                            const SizedBox(height: 10),

                                            Text(
                                              "Status : ${detail["status"]}",
                                            ),

                                            const SizedBox(height: 10),

                                            Text(
                                              "Materi : ${detail["materi"] ?? "-"}",
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text("Tutup"),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  width: 85,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: sudahAda
                                        ? Colors.green
                                        : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          sudahAda
                                              ? Icons.check_circle
                                              : Icons.radio_button_unchecked,
                                          size: 18,
                                          color: sudahAda
                                              ? Colors.white
                                              : Colors.black54,
                                        ),

                                        const SizedBox(width: 5),

                                        Text(
                                          "Sesi $sesi",
                                          style: TextStyle(
                                            color: sudahAda
                                                ? Colors.white
                                                : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
