import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditProfilPage extends StatefulWidget {
  final Map dataUser;

  const EditProfilPage({super.key, required this.dataUser});

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  final namaController = TextEditingController();
  final nimController = TextEditingController();
  final jurusanController = TextEditingController();
  final alamatController = TextEditingController();

  @override
  void initState() {
    super.initState();

    namaController.text = widget.dataUser["nama"] ?? "";
    nimController.text = widget.dataUser["nim"] ?? "";
    jurusanController.text = widget.dataUser["jurusan"] ?? "";
    alamatController.text = widget.dataUser["alamat"] ?? "";
  }

  Future updateData() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_profil.php"),
      body: {
        "nim": nimController.text,
        "nama": namaController.text,
        "jurusan": jurusanController.text,
        "alamat": alamatController.text,
      },
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profil berhasil diperbarui")),
      );
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    nimController.dispose();
    jurusanController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Edit Profil Mahasiswa",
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

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "NIM",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: jurusanController,
              decoration: const InputDecoration(
                labelText: "Jurusan",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: alamatController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Alamat",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updateData,
                child: const Text("SIMPAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
