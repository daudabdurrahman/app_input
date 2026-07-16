import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditMataKuliahPage extends StatefulWidget {
  final Map dataMK;

  const EditMataKuliahPage({super.key, required this.dataMK});

  @override
  State<EditMataKuliahPage> createState() => _EditMataKuliahPageState();
}

class _EditMataKuliahPageState extends State<EditMataKuliahPage> {
  final kodeController = TextEditingController();
  final namaController = TextEditingController();
  final sksController = TextEditingController();

  List dosenList = [];

  String? selectedDosen;

  Future getDosen() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_dosen.php"),
    );

    setState(() {
      dosenList = jsonDecode(response.body);
    });
  }

  String? selectedSemester;

  @override
  void initState() {
    super.initState();
    kodeController.text = widget.dataMK['kode_mk'];
    namaController.text = widget.dataMK['nama_mk'];
    sksController.text = widget.dataMK['sks'].toString();
    selectedSemester = widget.dataMK['semester'].toString();
    selectedDosen = widget.dataMK['dosen_pengampu'].toString();
    getDosen();
  }

  Future updateData() async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/update_mata_kuliah.php"),
      body: {
        "id": widget.dataMK['id'].toString(),
        "kode_mk": kodeController.text,
        "nama_mk": namaController.text,
        "sks": sksController.text,
        "semester": selectedSemester,
        "dosen_pengampu": selectedDosen.toString(),
      },
    );

    var data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mata kuliah berhasil diupdate")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Edit Mata Kuliah",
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
            TextField(
              controller: kodeController,
              decoration: const InputDecoration(
                labelText: "Kode Mata Kuliah",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: "Nama Mata Kuliah",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: sksController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "SKS",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedSemester,
              decoration: const InputDecoration(
                labelText: "Semester",
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                8,
                (index) => DropdownMenuItem(
                  value: (index + 1).toString(),
                  child: Text("Semester ${index + 1}"),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  selectedSemester = value;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField(
              initialValue: selectedDosen,
              decoration: const InputDecoration(
                labelText: "Dosen Pengampu",
                border: OutlineInputBorder(),
              ),

              items: dosenList.map((dosen) {
                return DropdownMenuItem(
                  value: dosen['id'].toString(),
                  child: Text(dosen['nama']),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedDosen = value.toString();
                });
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: updateData,
                child: const Text("UPDATE MATA KULIAH"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
