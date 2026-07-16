import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'input_nilai_page.dart';

class ListMahasiswaDosenPage extends StatefulWidget {
  final int dosenId;

  const ListMahasiswaDosenPage({super.key, required this.dosenId});

  @override
  State<ListMahasiswaDosenPage> createState() => _ListMahasiswaDosenPageState();
}

class _ListMahasiswaDosenPageState extends State<ListMahasiswaDosenPage> {
  List data = [];
  bool isLoading = true;

  Future getData() async {
    try {
      print("DOSEN ID = ${widget.dosenId}");

      final response = await http.get(
        Uri.parse(
          "http://192.168.18.57/flutter_api/get_matakuliah_dosen.php?dosen_id=${widget.dosenId}",
        ),
      );

      data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          data = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Map<String, List> kelompokSemester() {
    Map<String, List> hasil = {};
    for (var item in data) {
      String semester = item['semester'];
      if (!hasil.containsKey(semester)) {
        hasil[semester] = [];
      }
      hasil[semester]!.add(item);
    }
    return hasil;
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Input Nilai Mahasiswa",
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

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : data.isEmpty
          ? const Center(
              child: Text(
                "Belum ada mata kuliah yang diajarkan",
                style: TextStyle(fontSize: 16),
              ),
            )
          : Builder(
              builder: (context) {
                final semesterData = kelompokSemester();

                return ListView(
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
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),

                            elevation: 6,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: Padding(
                              padding: const EdgeInsets.all(16),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Row(
                                    children: [
                                      const CircleAvatar(
                                        radius: 26,
                                        child: Icon(Icons.menu_book),
                                      ),

                                      const SizedBox(width: 15),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [
                                            Text(
                                              mk['nama_mk'],
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            Text(
                                              mk['kode_mk'],
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 15),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.people,
                                        color: Colors.blue,
                                      ),

                                      const SizedBox(width: 8),

                                      Text(
                                        "${mk['jumlah_mahasiswa']} Mahasiswa",
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 15),

                                  SizedBox(
                                    width: double.infinity,

                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.edit),

                                      label: const Text("INPUT NILAI"),

                                      onPressed: () {
                                        Navigator.push(
                                          context,

                                          MaterialPageRoute(
                                            builder: (_) => InputNilaiPage(
                                              mataKuliahId: mk['id'].toString(),
                                              namaMk: mk['nama_mk'],
                                              kodeMk: mk['kode_mk'],
                                              semester: mk['semester'],
                                              dosenId: widget.dosenId
                                                  .toString(),
                                            ),
                                          ),
                                        );
                                      },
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
                );
              },
            ),
    );
  }
}
