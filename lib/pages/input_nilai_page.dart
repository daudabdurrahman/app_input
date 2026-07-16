import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class InputNilaiPage extends StatefulWidget {
  final String mataKuliahId;
  final String namaMk;
  final String kodeMk;
  final String semester;
  final String dosenId;

  const InputNilaiPage({
    super.key,
    required this.mataKuliahId,
    required this.namaMk,
    required this.kodeMk,
    required this.semester,
    required this.dosenId,
  });

  @override
  State<InputNilaiPage> createState() => _InputNilaiPageState();
}

class _InputNilaiPageState extends State<InputNilaiPage> {
  List mahasiswa = [];

  Map<String, TextEditingController> tugasController = {};
  Map<String, TextEditingController> utsController = {};
  Map<String, TextEditingController> uasController = {};

  bool isLoading = true;

  Future getMahasiswa() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_mahasiswa_matakuliah.php?mk_id=${widget.mataKuliahId}",
      ),
    );

    if (response.statusCode == 200) {
      setState(() {
        mahasiswa = jsonDecode(response.body);

        for (var mhs in mahasiswa) {
          tugasController[mhs['nim']] = TextEditingController();
          utsController[mhs['nim']] = TextEditingController();
          uasController[mhs['nim']] = TextEditingController();
        }

        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getMahasiswa();
  }

  @override
  void dispose() {
    for (var c in tugasController.values) {
      c.dispose();
    }
    for (var c in utsController.values) {
      c.dispose();
    }
    for (var c in uasController.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future simpanSemua() async {
    for (var mhs in mahasiswa) {
      final response = await http.post(
        Uri.parse("http://192.168.18.57/flutter_api/input_nilai.php"),
        body: {
          "nim": mhs['nim'],
          "mata_kuliah_id": widget.mataKuliahId,
          "dosen_id": widget.dosenId,
          "tugas": tugasController[mhs['nim']]!.text,
          "uts": utsController[mhs['nim']]!.text,
          "uas": uasController[mhs['nim']]!.text,
        },
      );
      print(response.body);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Semua nilai berhasil disimpan"),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Input Nilai Mahasiswa",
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

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : mahasiswa.isEmpty
          ? const Center(
              child: Text(
                "Belum ada mahasiswa mengambil mata kuliah ini",
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              children: [
                /// HEADER MATA KULIAH
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.namaMk,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Kode : ${widget.kodeMk}",
                        style: const TextStyle(color: Colors.white),
                      ),

                      Text(
                        "Semester : ${widget.semester}",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: mahasiswa.length,

                    itemBuilder: (context, index) {
                      final mhs = mahasiswa[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        elevation: 4,

                        child: Padding(
                          padding: const EdgeInsets.all(15),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                mhs['nama'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),

                              Text("NIM : ${mhs['nim']}"),

                              const SizedBox(height: 15),

                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: tugasController[mhs['nim']],
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: "Tugas",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: TextField(
                                      controller: utsController[mhs['nim']],
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: "UTS",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  Expanded(
                                    child: TextField(
                                      controller: uasController[mhs['nim']],
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: "UAS",
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(15),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("SIMPAN SEMUA NILAI"),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: simpanSemua,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
