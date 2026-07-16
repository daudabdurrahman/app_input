import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'dart:io';
import 'package:file_picker/file_picker.dart';

class PresensiPage extends StatefulWidget {
  final int perkuliahanId;
  final int jadwalId;
  final int mkId;

  const PresensiPage({
    super.key,
    required this.perkuliahanId,
    required this.jadwalId,
    required this.mkId,
  });

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  List mahasiswa = [];

  File? fileMateri;
  bool saving = false;

  Future simpanSesi() async {
    if (saving) return;
    List presensi = [];
    for (var mhs in mahasiswa) {
      presensi.add({
        "nim": mhs['nim'].toString(),

        "status": statusMahasiswa[mhs['nim'].toString()] ?? "hadir",
      });
    }
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/simpan_sesi.php"),

      body: {
        "perkuliahan_id": widget.perkuliahanId.toString(),
        "materi": materiController.text,
        "berita_acara": beritaController.text,
        "presensi": jsonEncode(presensi),
      },
    );
    final hasil = jsonDecode(response.body);
    if (hasil["success"] == true) {
      await uploadMateri();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Sesi berhasil disimpan"),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        saving = true;
      });

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan")));
    }
  }

  Future uploadMateri() async {
    if (fileMateri == null) return;
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("http://192.168.18.57/flutter_api/upload_materi.php"),
    );
    request.fields["perkuliahan_id"] = widget.perkuliahanId.toString();
    request.files.add(
      await http.MultipartFile.fromPath("file", fileMateri!.path),
    );
    await request.send();
  }

  Future pilihMateri() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["pdf", "ppt", "pptx", "doc", "docx"],
    );

    if (result != null) {
      setState(() {
        fileMateri = File(result.files.single.path!);
      });
    }
  }

  final materiController = TextEditingController();
  final beritaController = TextEditingController();

  Map<String, String> statusMahasiswa = {};

  Future getMahasiswa() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_mahasiswa_presensi.php?jadwal_id=${widget.jadwalId}",
      ),
    );

    if (response.statusCode == 200) {
      setState(() {
        mahasiswa = jsonDecode(response.body);

        for (var mhs in mahasiswa) {
          statusMahasiswa[mhs['nim'].toString()] = "hadir";
        }
      });
    }
  }

  @override
  void dispose() {
    materiController.dispose();
    beritaController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    getMahasiswa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sesi Perkuliahan")),

      body: mahasiswa.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Materi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: materiController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Masukkan materi perkuliahan",
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Berita Acara",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: beritaController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Masukkan berita acara",
                    ),
                  ),

                  const SizedBox(height: 25),
                  const Divider(),
                  const Text(
                    "Presensi Mahasiswa",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mahasiswa.length,
                    itemBuilder: (context, index) {
                      final mhs = mahasiswa[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 15),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mhs['nama'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(mhs['nim']),

                              const SizedBox(height: 10),

                              DropdownButtonFormField<String>(
                                initialValue:
                                    statusMahasiswa[mhs['nim'].toString()],
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: "hadir",
                                    child: Text("Hadir"),
                                  ),

                                  DropdownMenuItem(
                                    value: "izin",
                                    child: Text("Izin"),
                                  ),

                                  DropdownMenuItem(
                                    value: "sakit",
                                    child: Text("Sakit"),
                                  ),

                                  DropdownMenuItem(
                                    value: "alfa",
                                    child: Text("Alfa"),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    statusMahasiswa[mhs['nim'].toString()] =
                                        value!;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: saving ? null : simpanSesi,
                      icon: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(saving ? "Menyimpan..." : "SIMPAN"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
