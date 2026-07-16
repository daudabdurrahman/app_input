import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditJadwalPage extends StatefulWidget {
  final Map dataJadwal;

  const EditJadwalPage({super.key, required this.dataJadwal});

  @override
  State<EditJadwalPage> createState() => _EditJadwalPageState();
}

class _EditJadwalPageState extends State<EditJadwalPage> {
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

    selectedMK = widget.dataJadwal["mata_kuliah_id"].toString();

    selectedHari = widget.dataJadwal["hari"];

    jamMulaiController.text = widget.dataJadwal["jam_mulai"];

    jamSelesaiController.text = widget.dataJadwal["jam_selesai"];

    ruanganController.text = widget.dataJadwal["ruangan"];

    getMataKuliah();
  }

  Future pilihJamMulai() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        jamMulaiController.text =
            "${picked.hour.toString().padLeft(2, '0')}:"
            "${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  Future pilihJamSelesai() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        jamSelesaiController.text =
            "${picked.hour.toString().padLeft(2, '0')}:"
            "${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  Future updateData() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_jadwal.php"),
      body: {
        "id": widget.dataJadwal["id"].toString(),
        "mata_kuliah_id": selectedMK,
        "hari": selectedHari,
        "jam_mulai": jamMulaiController.text,
        "jam_selesai": jamSelesaiController.text,
        "ruangan": ruanganController.text,
      },
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jadwal berhasil diperbarui")),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(hasil["message"] ?? "Gagal update jadwal")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Jadwal")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            // Mata Kuliah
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

            // Hari
            DropdownButtonFormField(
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
                  selectedHari = value.toString();
                });
              },
            ),

            const SizedBox(height: 15),

            // Jam mulai
            TextField(
              controller: jamMulaiController,
              readOnly: true,
              onTap: pilihJamMulai,
              decoration: const InputDecoration(
                labelText: "Jam Mulai",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.access_time),
              ),
            ),

            const SizedBox(height: 15),

            // Jam selesai
            TextField(
              controller: jamSelesaiController,
              readOnly: true,
              onTap: pilihJamSelesai,
              decoration: const InputDecoration(
                labelText: "Jam Selesai",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.access_time),
              ),
            ),

            const SizedBox(height: 15),

            // Ruangan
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
                onPressed: updateData,
                child: const Text("UPDATE JADWAL"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
