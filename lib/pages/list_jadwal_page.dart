import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'tambah_jadwal_page.dart';
import 'edit_jadwal_page.dart';

class ListJadwalPage extends StatefulWidget {
  const ListJadwalPage({super.key});

  @override
  State<ListJadwalPage> createState() => _ListJadwalPageState();
}

class _ListJadwalPageState extends State<ListJadwalPage> {
  List data = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_jadwal.php"),
    );

    setState(() {
      data = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future hapusJadwal(String id) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/hapus_jadwal.php"),
      body: {"id": id},
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      getData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Jadwal Perkuliahan",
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

      body: ListView.builder(
        itemCount: data.length,

        itemBuilder: (context, index) {
          String semesterSekarang = data[index]['semester'].toString();

          String hariSekarang = data[index]['hari'];

          bool tampilSemester =
              index == 0 ||
              data[index]['semester'].toString() !=
                  data[index - 1]['semester'].toString();

          bool tampilHari =
              index == 0 ||
              data[index]['hari'] != data[index - 1]['hari'] ||
              data[index]['semester'].toString() !=
                  data[index - 1]['semester'].toString();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // HEADER SEMESTER
              if (tampilSemester)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 20,
                    bottom: 10,
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        "Semester $semesterSekarang",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Divider(thickness: 2),
                    ],
                  ),
                ),

              // HEADER HARI
              if (tampilHari)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 10, bottom: 10),

                  child: Text(
                    hariSekarang,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ),

              Card(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),

                child: ListTile(
                  leading: const Icon(Icons.schedule),

                  title: Text(
                    data[index]['nama_mk'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(
                    "${data[index]['jam_mulai']} - "
                    "${data[index]['jam_selesai']}\n"
                    "Ruangan : "
                    "${data[index]['ruangan']}\n"
                    "Dosen : "
                    "${data[index]['nama_dosen']}",
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () async {
                          var hasil = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditJadwalPage(dataJadwal: data[index]),
                            ),
                          );

                          if (hasil == true) {
                            getData();
                          }
                        },
                      ),

                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text("Hapus Jadwal"),

                                content: const Text(
                                  "Apakah yakin ingin menghapus jadwal ini?",
                                ),

                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text("Batal"),
                                  ),

                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);

                                      hapusJadwal(data[index]['id'].toString());
                                    },
                                    child: const Text("Hapus"),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),

        onPressed: () async {
          var hasil = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahJadwalPage()),
          );

          if (hasil == true) {
            getData();
          }
        },
      ),
    );
  }
}
