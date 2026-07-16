import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TambahMahasiswaPage extends StatefulWidget {
  const TambahMahasiswaPage({super.key});

  @override
  State<TambahMahasiswaPage> createState() => _TambahMahasiswaPageState();
}

class _TambahMahasiswaPageState extends State<TambahMahasiswaPage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;

  Future tambahMahasiswa() async {
    try {
      print("Mulai kirim data");

      var response = await http.post(
        Uri.parse("http://192.168.18.57/flutter_api/tambah_mahasiswa.php"),
        body: {
          "nim": nimController.text,
          "nama": namaController.text,
          "username": usernameController.text,
          "password": passwordController.text,
        },
      );

      var data = jsonDecode(response.body);

      if (data["success"] == true) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data["message"])));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Tambah Mahasiswa",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: Row(
              children: [
                Icon(Icons.circle, color: Colors.green, size: 15),
                SizedBox(width: 5),
                Text("Online", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nimController,
              decoration: const InputDecoration(labelText: "NIM"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: "Nama"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: "Username"),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : tambahMahasiswa,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Simpan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
