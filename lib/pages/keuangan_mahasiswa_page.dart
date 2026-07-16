import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

import 'package:flutter/foundation.dart';

class KeuanganMahasiswaPage extends StatefulWidget {
  final String nim;

  const KeuanganMahasiswaPage({super.key, required this.nim});

  @override
  State<KeuanganMahasiswaPage> createState() => _KeuanganMahasiswaPageState();
}

class _KeuanganMahasiswaPageState extends State<KeuanganMahasiswaPage> {
  List data = [];

  Uint8List? imageBytes;
  String? imageName;

  Future getData() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_keuangan_mahasiswa.php?nim=${widget.nim}",
      ),
    );

    setState(() {
      data = jsonDecode(response.body);
    });
  }

  Future pilihFoto() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      imageBytes = result.files.first.bytes;
      imageName = result.files.first.name;
    }
  }

  Future uploadBukti(String id) async {
    if (imageBytes == null) return;

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("http://192.168.18.57/flutter_api/upload_bukti_pembayaran.php"),
    );

    request.fields["id"] = id;

    request.files.add(
      http.MultipartFile.fromBytes("image", imageBytes!, filename: imageName),
    );

    var response = await request.send();

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bukti pembayaran berhasil diupload")),
      );

      imageBytes = null;
      imageName = null;

      getData();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload gagal")));
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Color warnaStatus(String status) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Tagihan",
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

            child: Padding(
              padding: const EdgeInsets.all(15),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    data[index]['jenis_pembayaran'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text("Semester ${data[index]['semester']}"),

                  Text("Rp ${data[index]['nominal']}"),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),

                    decoration: BoxDecoration(
                      color: warnaStatus(data[index]['status']),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      data[index]['status'],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (data[index]['status'] == "belum_bayar")
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await pilihFoto();

                              if (imageBytes != null) {
                                await uploadBukti(data[index]['id'].toString());
                              }
                            },
                            child: const Text("UPLOAD BUKTI"),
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
    );
  }
}
