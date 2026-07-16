import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TambahJadwalPage extends StatefulWidget {
  const TambahJadwalPage({super.key});

  @override
  State<TambahJadwalPage> createState() => _TambahJadwalPageState();
}

class _TambahJadwalPageState extends State<TambahJadwalPage> {
  List mataKuliah = [];

  String? selectedMK;
  String? selectedHari;

  final jamMulaiController = TextEditingController();
  final jamSelesaiController = TextEditingController();
  final ruanganController = TextEditingController();

  Future getMataKuliah() async {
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
    getMataKuliah();
  }

  Future simpan() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tambah_jadwal.php"),

      body: {
        "mata_kuliah_id": selectedMK,
        "hari": selectedHari,
        "jam_mulai": jamMulaiController.text,
        "jam_selesai": jamSelesaiController.text,
        "ruangan": ruanganController.text,
      },
    );

    if (selectedMK == null ||
        selectedHari == null ||
        jamMulaiController.text.isEmpty ||
        jamSelesaiController.text.isEmpty ||
        ruanganController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Semua data wajib diisi")));

      return;
    }

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Tambah Jadwal",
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Dropdown Mata Kuliah
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: selectedMK,
              decoration: const InputDecoration(
                labelText: "Pilih Mata Kuliah",
                border: OutlineInputBorder(),
              ),
              items: mataKuliah.map<DropdownMenuItem<String>>((mk) {
                return DropdownMenuItem<String>(
                  value: mk['id'].toString(),
                  child: Text(
                    "SMT ${mk['semester']} | ${mk['kode_mk']} | ${mk['nama_mk']}",
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedMK = value;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedHari,
              decoration: const InputDecoration(
                labelText: "Hari",
                border: OutlineInputBorder(),
              ),

              items: const [
                DropdownMenuItem(value: "Senin", child: Text("Senin")),
                DropdownMenuItem(value: "Selasa", child: Text("Selasa")),
                DropdownMenuItem(value: "Rabu", child: Text("Rabu")),
                DropdownMenuItem(value: "Kamis", child: Text("Kamis")),
                DropdownMenuItem(value: "Jumat", child: Text("Jumat")),
              ],

              onChanged: (value) {
                setState(() {
                  selectedHari = value;
                });
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: jamMulaiController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Jam Mulai",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.access_time),
              ),
              onTap: () async {
                TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  jamMulaiController.text =
                      "${picked.hour.toString().padLeft(2, '0')}:"
                      "${picked.minute.toString().padLeft(2, '0')}";
                }
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: jamSelesaiController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Jam Selesai",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.access_time),
              ),
              onTap: () async {
                TimeOfDay? picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  jamSelesaiController.text =
                      "${picked.hour.toString().padLeft(2, '0')}:"
                      "${picked.minute.toString().padLeft(2, '0')}";
                }
              },
            ),

            const SizedBox(height: 15),

            TextField(
              controller: ruanganController,
              decoration: const InputDecoration(
                labelText: "Ruangan",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: simpan,
                child: const Text("SIMPAN JADWAL"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
