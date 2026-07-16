import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'edit_profil_page.dart';
import 'tambah_mahasiswa_page.dart';

class ListMahasiswaPage extends StatefulWidget {
  final String role;
  final String? nim;

  const ListMahasiswaPage({super.key, required this.role, this.nim});

  @override
  State<ListMahasiswaPage> createState() => _ListMahasiswaPageState();
}

class _ListMahasiswaPageState extends State<ListMahasiswaPage> {
  List dataMahasiswa = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_users.php?role=mahasiswa",
      ),
    );

    setState(() {
      dataMahasiswa = jsonDecode(response.body);
    });
  }

  Future hapusData(String id) async {
    var response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/delete_user.php"),
      body: {"id": id},
    );

    var data = jsonDecode(response.body);

    if (data["success"] == true) {
      getData();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Data berhasil dihapus")));
    }
  }

  Future konfirmasiHapus(String id, String nama) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Konfirmasi Hapus"),

          content: Text(
            "Apakah Anda yakin ingin menghapus data mahasiswa\n\n$nama ?",
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("BATAL"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                hapusData(id);
              },

              child: const Text("HAPUS"),
            ),
          ],
        );
      },
    );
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
          "Data Mahasiswa",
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

      floatingActionButton: widget.role == "admin"
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TambahMahasiswaPage(),
                  ),
                );

                getData();
              },
            )
          : null,

      body: ListView.builder(
        itemCount: dataMahasiswa.length,

        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),

            child: ListTile(
              title: Text(dataMahasiswa[index]['nama']),

              subtitle: Text(
                "${dataMahasiswa[index]['nim']}\n"
                "${dataMahasiswa[index]['jurusan']}",
              ),

              trailing: widget.role == "admin"
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () async {
                            final hasil = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProfilPage(
                                  dataUser: dataMahasiswa[index],
                                ),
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
                            konfirmasiHapus(
                              dataMahasiswa[index]['id'],
                              dataMahasiswa[index]['nama'],
                            );
                          },
                        ),
                      ],
                    )
                  : widget.role == "mahasiswa"
                  ? IconButton(
                      icon: const Icon(Icons.edit_location, color: Colors.blue),
                      onPressed: () {
                        // nanti digunakan untuk edit alamat saja
                      },
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
