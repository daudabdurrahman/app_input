import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GantiAkunPage extends StatefulWidget {
  final String nim;

  const GantiAkunPage({super.key, required this.nim});

  @override
  State<GantiAkunPage> createState() => _GantiAkunPageState();
}

class _GantiAkunPageState extends State<GantiAkunPage> {
  final username = TextEditingController();
  final password = TextEditingController();
  final konfirmasi = TextEditingController();

  Future simpan() async {
    if (password.text != konfirmasi.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Konfirmasi password tidak sama")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_akun.php"),
      body: {
        "nim": widget.nim,
        "username": username.text,
        "password": password.text,
      },
    );

    var data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Akun berhasil diperbarui")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ganti Username & Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: username,
              decoration: const InputDecoration(
                labelText: "Username Baru",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password Baru",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: konfirmasi,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Konfirmasi Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpan,
                child: const Text("SIMPAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
