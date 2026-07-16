import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditNilaiPage extends StatefulWidget {
  final Map dataNilai;

  const EditNilaiPage({super.key, required this.dataNilai});

  @override
  State<EditNilaiPage> createState() => _EditNilaiPageState();
}

class _EditNilaiPageState extends State<EditNilaiPage> {
  final tugasController = TextEditingController();
  final utsController = TextEditingController();
  final uasController = TextEditingController();

  @override
  void initState() {
    super.initState();

    tugasController.text = widget.dataNilai['tugas'].toString();

    utsController.text = widget.dataNilai['uts'].toString();

    uasController.text = widget.dataNilai['uas'].toString();
  }

  Future updateData() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_nilai.php"),
      body: {
        "id": widget.dataNilai['id'].toString(),
        "tugas": tugasController.text,
        "uts": utsController.text,
        "uas": uasController.text,
      },
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nilai berhasil diupdate")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Nilai")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: "Mahasiswa",
                border: const OutlineInputBorder(),
                hintText:
                    "${widget.dataNilai['nim']} - ${widget.dataNilai['nama']}",
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: "Mata Kuliah",
                border: const OutlineInputBorder(),
                hintText: widget.dataNilai['nama_mk'],
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: tugasController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nilai Tugas",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: utsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nilai UTS",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: uasController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Nilai UAS",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: updateData,
                child: const Text("UPDATE NILAI"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
