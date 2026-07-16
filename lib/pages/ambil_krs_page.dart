import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AmbilKrsPage extends StatefulWidget {
  final String nim;

  const AmbilKrsPage({super.key, required this.nim});

  @override
  State<AmbilKrsPage> createState() => _AmbilKrsPageState();
}

class _AmbilKrsPageState extends State<AmbilKrsPage> {
  List mataKuliah = [];
  List<String> selectedMk = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_mata_kuliah.php?nim=${widget.nim}",
      ),
    );

    setState(() {
      mataKuliah = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Map<String, List> kelompokSemester() {
    Map<String, List> hasil = {};
    for (var mk in mataKuliah) {
      String semester = mk['semester'].toString();
      if (!hasil.containsKey(semester)) {
        hasil[semester] = [];
      }
      hasil[semester]!.add(mk);
    }
    return hasil;
  }

  Future ambilKrs(String mataKuliahId) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tambah_krs.php"),
      body: {"nim": widget.nim, "mata_kuliah_id": mataKuliahId},
    );
    print(response.body);
    var hasil = jsonDecode(response.body);
    if (hasil["success"] == true) {
      return true;
    } else {
      return false;
    }
  }

  Future ambilSemua() async {
    int berhasil = 0;
    for (String mk in selectedMk) {
      bool sukses = await ambilKrs(mk);
      if (sukses) {
        berhasil++;
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$berhasil mata kuliah berhasil diambil"),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final semesterData = kelompokSemester();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Ambil Mata Kuliah",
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

      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: semesterData.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                      child: Text(
                        "Semester ${entry.key}",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ...entry.value.map((mk) {
                      bool sudahDiambil = mk['sudah_diambil'].toString() == "1";

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),

                        child: CheckboxListTile(
                          value: sudahDiambil
                              ? true
                              : selectedMk.contains(mk['id'].toString()),

                          onChanged: sudahDiambil
                              ? null
                              : (value) {
                                  setState(() {
                                    if (value == true) {
                                      selectedMk.add(mk['id'].toString());
                                    } else {
                                      selectedMk.remove(mk['id'].toString());
                                    }
                                  });
                                },

                          title: Text(
                            mk['nama_mk'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${mk['kode_mk']} • ${mk['sks']} SKS"),

                              Text("Dosen : ${mk['nama_dosen']}"),

                              if (sudahDiambil)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                    "✓ Mata kuliah sudah diambil",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }).toList(),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(15),

            width: double.infinity,

            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle),
              label: Text("AMBIL MATA KULIAH (${selectedMk.length})"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
              ),

              onPressed: selectedMk.isEmpty
                  ? null
                  : () async {
                      int berhasil = 0;

                      for (String mk in selectedMk) {
                        bool sukses = await ambilKrs(mk);

                        if (sukses) {
                          berhasil++;
                        }
                      }

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "$berhasil mata kuliah berhasil diambil",
                          ),

                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pop(context, true);
                    },
            ),
          ),
        ],
      ),
    );
  }
}
