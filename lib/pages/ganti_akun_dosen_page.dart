import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GantiAkunDosenPage extends StatefulWidget {
  final String usernameLama;

  const GantiAkunDosenPage({super.key, required this.usernameLama});

  @override
  State<GantiAkunDosenPage> createState() => _GantiAkunDosenPageState();
}

class _GantiAkunDosenPageState extends State<GantiAkunDosenPage> {
  final usernameBaru = TextEditingController();
  final passwordBaru = TextEditingController();
  final konfirmasiPassword = TextEditingController();

  Future simpan() async {
    if (passwordBaru.text != konfirmasiPassword.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Konfirmasi password tidak sama")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_akun_dosen.php"),
      body: {
        "username_lama": widget.usernameLama,
        "username_baru": usernameBaru.text,
        "password": passwordBaru.text,
      },
    );

    var data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Akun dosen berhasil diperbarui")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ganti Akun Dosen")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: usernameBaru,
              decoration: const InputDecoration(
                labelText: "Username Baru",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: passwordBaru,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password Baru",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: konfirmasiPassword,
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
