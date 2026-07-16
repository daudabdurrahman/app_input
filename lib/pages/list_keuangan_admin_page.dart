import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'tambah_tagihan_page.dart';

class ListKeuanganAdminPage extends StatefulWidget {
  const ListKeuanganAdminPage({super.key});

  @override
  State<ListKeuanganAdminPage> createState() => _ListKeuanganAdminPageState();
}

class _ListKeuanganAdminPageState extends State<ListKeuanganAdminPage> {
  List data = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_keuangan_admin.php"),
    );

    setState(() {
      data = jsonDecode(response.body);
    });
  }

  Future updateStatus(String id, String status) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_status_keuangan.php"),
      body: {"id": id, "status": status},
    );

    print(response.body);

    getData();
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "lunas":
        return Colors.green;

      case "menunggu_verifikasi":
        return Colors.orange;

      case "ditolak":
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  String formatStatus(String status) {
    switch (status) {
      case "menunggu_verifikasi":
        return "Menunggu Verifikasi";

      case "belum_bayar":
        return "Belum Bayar";

      case "lunas":
        return "Lunas";

      case "ditolak":
        return "Ditolak";

      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Keuangan Mahasiswa",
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
          return Card(
            margin: const EdgeInsets.all(10),

            child: ListTile(
              title: Text("${data[index]['nim']} - ${data[index]['nama']}"),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(data[index]['jenis_pembayaran']),
                  Text("Semester ${data[index]['semester']}"),
                  Text("Rp ${data[index]['nominal']}"),

                  const SizedBox(height: 5),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),

                    decoration: BoxDecoration(
                      color: getStatusColor(data[index]['status']),

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      formatStatus(data[index]['status']),

                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text("Lihat Bukti"),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) {
                          return AlertDialog(
                            title: const Text("Bukti Pembayaran"),
                            content: InteractiveViewer(
                              child: Image.network(
                                "http://localhost/flutter_api/uploads/${data[index]['bukti_pembayaran']}",
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const CircularProgressIndicator();
                                    },

                                errorBuilder: (context, error, stackTrace) {
                                  print(error);
                                  print(stackTrace);
                                  return const Text("Gagal memuat gambar");
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          onPressed: () {
                            updateStatus(data[index]['id'].toString(), "lunas");
                          },
                          child: const Text("Approve"),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            updateStatus(
                              data[index]['id'].toString(),
                              "ditolak",
                            );
                          },
                          child: const Text("Tolak"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),

        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahTagihanPage()),
          );

          getData();
        },
      ),
    );
  }
}
