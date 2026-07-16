import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TambahNilaiPage extends StatefulWidget {
  const TambahNilaiPage({super.key});

  @override
  State<TambahNilaiPage> createState() => _TambahNilaiPageState();
}

class _TambahNilaiPageState extends State<TambahNilaiPage> {
  List mahasiswa = [];
  List mataKuliah = [];

  String? selectedMahasiswa;
  String? selectedMK;

  final tugasController = TextEditingController();
  final utsController = TextEditingController();
  final uasController = TextEditingController();

  Future getMahasiswa() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_mahasiswa.php"),
    );

    setState(() {
      mahasiswa = jsonDecode(response.body);
    });
  }

  Future getMK() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_mata_kuliah.php"),
    );

    setState(() {
      mataKuliah = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getMahasiswa();
    getMK();
  }

  Future simpan() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tambah_nilai.php"),
      body: {
        "nim": selectedMahasiswa,
        "mata_kuliah_id": selectedMK,
        "tugas": tugasController.text,
        "uts": utsController.text,
        "uas": uasController.text,
      },
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nilai berhasil ditambahkan")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Nilai")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            DropdownButtonFormField(
              initialValue: selectedMahasiswa,
              decoration: const InputDecoration(
                labelText: "Mahasiswa",
                border: OutlineInputBorder(),
              ),
              items: mahasiswa.map((mhs) {
                return DropdownMenuItem(
                  value: mhs['nim'],
                  child: Text("${mhs['nim']} - ${mhs['nama']}"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedMahasiswa = value.toString();
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField(
              initialValue: selectedMK,
              decoration: const InputDecoration(
                labelText: "Mata Kuliah",
                border: OutlineInputBorder(),
              ),
              items: mataKuliah.map((mk) {
                return DropdownMenuItem(
                  value: mk['id'].toString(),
                  child: Text("SMT ${mk['semester']} - ${mk['nama_mk']}"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedMK = value.toString();
                });
              },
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
                onPressed: simpan,
                child: const Text("SIMPAN NILAI"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
