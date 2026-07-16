import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'edit_dosen_page.dart';
import 'tambah_dosen_page.dart';

class ListDosenPage extends StatefulWidget {
  final String role;

  const ListDosenPage({super.key, required this.role});

  @override
  State<ListDosenPage> createState() => _ListDosenPageState();
}

class _ListDosenPageState extends State<ListDosenPage> {
  List dataDosen = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_users.php?role=dosen"),
    );

    setState(() {
      dataDosen = jsonDecode(response.body);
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data dosen berhasil dihapus")),
      );
    }
  }

  Future konfirmasiHapus(String id, String nama) async {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Konfirmasi Hapus"),
          content: Text("Apakah Anda yakin ingin menghapus dosen $nama ?"),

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
                hapusData(id);
              },
              child: const Text("Hapus"),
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
          "Data Dosen",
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
                final hasil = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TambahDosenPage()),
                );

                if (hasil == true) {
                  getData();
                }
              },
            )
          : null,

      body: ListView.builder(
        itemCount: dataDosen.length,

        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),

            child: ListTile(
              title: Text(dataDosen[index]["nama"]),

              subtitle: Text(dataDosen[index]["username"]),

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
                                builder: (_) =>
                                    EditDosenPage(dataUser: dataDosen[index]),
                              ),
                            );

                            if (hasil == true) {
                              getData();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Data dosen berhasil diperbarui",
                                  ),
                                ),
                              );
                            }
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            konfirmasiHapus(
                              dataDosen[index]["id"].toString(),
                              dataDosen[index]["nama"],
                            );
                          },
                        ),
                      ],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
