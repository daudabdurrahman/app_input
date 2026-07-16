import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TambahTagihanPage extends StatefulWidget {
  const TambahTagihanPage({super.key});

  @override
  State<TambahTagihanPage> createState() => _TambahTagihanPageState();
}

class _TambahTagihanPageState extends State<TambahTagihanPage> {
  List mahasiswa = [];

  String? selectedNim;

  final jenisController = TextEditingController();
  final semesterController = TextEditingController();
  final nominalController = TextEditingController();

  Future getMahasiswa() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_mahasiswa_keuangan.php"),
    );

    setState(() {
      mahasiswa = jsonDecode(response.body);
    });
  }

  Future simpan() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tambah_tagihan.php"),

      body: {
        "nim": selectedNim,
        "jenis_pembayaran": jenisController.text,
        "semester": semesterController.text,
        "nominal": nominalController.text,
      },
    );

    var hasil = jsonDecode(response.body);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(hasil["message"])));

    if (hasil["success"]) {
      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    getMahasiswa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Tambah Tagihan",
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
            DropdownButtonFormField(
              initialValue: selectedNim,

              items: mahasiswa.map((e) {
                return DropdownMenuItem(
                  value: e['nim'],

                  child: Text("${e['nim']} - ${e['nama']}"),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedNim = value.toString();
                });
              },

              decoration: const InputDecoration(
                labelText: "Pilih Mahasiswa",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: jenisController,

              decoration: const InputDecoration(
                labelText: "Jenis Pembayaran",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: semesterController,

              keyboardType: TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Semester",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: nominalController,

              keyboardType: TextInputType.number,

              decoration: const InputDecoration(
                labelText: "Nominal",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: simpan,

                child: const Text("SIMPAN TAGIHAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
