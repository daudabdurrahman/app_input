import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class JadwalMahasiswaPage extends StatefulWidget {
  final String nim;

  const JadwalMahasiswaPage({super.key, required this.nim});

  @override
  State<JadwalMahasiswaPage> createState() => _JadwalMahasiswaPageState();
}

class _JadwalMahasiswaPageState extends State<JadwalMahasiswaPage> {
  List data = [];

  Map<int, List> riwayat = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future getData() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.18.57/flutter_api/get_jadwal_mahasiswa.php?nim=${widget.nim}",
        ),
      );

      print(response.body);

      data = jsonDecode(response.body);

      for (var item in data) {
        print(item);

        await getRiwayat(int.parse(item["jadwal_id"].toString()));
      }

      setState(() {
        loading = false;
      });
    } catch (e) {
      print("ERROR = $e");
    }
  }

  Future getRiwayat(int jadwalId) async {
    print("JADWAL ID = $jadwalId");

    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_riwayat_sesi_mahasiswa.php?jadwal_id=$jadwalId",
      ),
    );

    print("RIWAYAT RESPONSE:");
    print(response.body);

    riwayat[jadwalId] = jsonDecode(response.body);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Jadwal Matakuliah",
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

                          const SizedBox(height: 5),

                          Text(
                            "Dosen : ${item["dosen"]}",
                            style: const TextStyle(fontWeight: FontWeight.w500),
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
                                int.parse(item["jadwal_id"].toString()),
                              )) {
                                sudahAda =
                                    riwayat[int.parse(
                                          item["jadwal_id"].toString(),
                                        )]!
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
                                      riwayat[int.parse(
                                            item["jadwal_id"].toString(),
                                          )]!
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
                                            const SizedBox(height: 8),
                                            Text("Hari : ${detail["hari"]}"),
                                            Text(
                                              "Jam : ${detail["jam_mulai"]} - ${detail["jam_selesai"]}",
                                            ),
                                            Text(
                                              "Ruangan : ${detail["ruangan"]}",
                                            ),
                                            const Divider(),
                                            Text(
                                              "Materi",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(detail["materi"] ?? "-"),
                                            const SizedBox(height: 10),
                                            Text(
                                              "Berita Acara",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(detail["berita_acara"] ?? "-"),
                                            const SizedBox(height: 10),
                                            Chip(label: Text(detail["status"])),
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
