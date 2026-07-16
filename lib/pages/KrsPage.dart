import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'ambil_krs_page.dart';

class KrsPage extends StatefulWidget {
  final String nim;
  final String nama;

  const KrsPage({super.key, required this.nim, required this.nama});

  @override
  State<KrsPage> createState() => _KrsPageState();
}

class _KrsPageState extends State<KrsPage> {
  List krsSaya = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_krs_mahasiswa.php?nim=${widget.nim}",
      ),
    );

    setState(() {
      krsSaya = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Map<String, List> kelompokSemester() {
    Map<String, List> hasil = {};
    for (var mk in krsSaya) {
      String semester = mk['semester'].toString();
      if (!hasil.containsKey(semester)) {
        hasil[semester] = [];
      }
      hasil[semester]!.add(mk);
    }
    return hasil;
  }

  Color getWarnaStatus(String status) {
    if (status == "disetujui") {
      return Colors.green;
    }

    if (status == "ditolak") {
      return Colors.red;
    }

    if (status == "pending") {
      return Colors.orange;
    }

    return Colors.grey;
  }

  Future ambilKrs(String mataKuliahId) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tambah_krs.php"),
      body: {"nim": widget.nim, "mata_kuliah_id": mataKuliahId},
    );

    var data = jsonDecode(response.body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(data["message"]),
        backgroundColor: data["success"] ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> cetakPdf(String semester, List mataKuliah) async {
    final pdf = pw.Document();

    int totalSKS = 0;

    for (var mk in mataKuliah) {
      totalSKS += int.parse(mk['sks'].toString());
    }

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  "KARTU RENCANA STUDI",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),

                pw.Text(
                  "Nama          : ${widget.nama}",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.Text(
                  "NIM           : ${widget.nim}",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.Text(
                  "Semester      : $semester",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.Text(
                  "Tanggal Cetak : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                  style: const pw.TextStyle(fontSize: 16),
                ),

                pw.Divider(),
                pw.SizedBox(height: 20),

                pw.Table.fromTextArray(
                  headers: const [
                    "No",
                    "Kode MK",
                    "Mata Kuliah",
                    "SKS",
                    "Status",
                  ],

                  data: List.generate(mataKuliah.length, (index) {
                    final mk = mataKuliah[index];

                    return [
                      "${index + 1}",
                      mk['kode_mk'],
                      mk['nama_mk'],
                      mk['sks'].toString(),
                      mk['status'],
                    ];
                  }),
                ),

                pw.SizedBox(height: 15),
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(
                    "Total SKS : $totalSKS",
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Kartu Rencana Studi",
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

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text("AMBIL MATA KULIAH"),
                onPressed: () async {
                  var hasil = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AmbilKrsPage(nim: widget.nim),
                    ),
                  );

                  if (hasil == true) {
                    getData();
                  }
                },
              ),
            ),
          ),

          Expanded(
            child: Builder(
              builder: (context) {
                final semesterData = kelompokSemester();

                return ListView(
                  children: semesterData.entries.map((entry) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Semester ${entry.key}",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              ElevatedButton.icon(
                                onPressed: () {
                                  cetakPdf(entry.key.toString(), entry.value);
                                },
                                icon: const Icon(Icons.picture_as_pdf),
                                label: const Text("PDF"),
                              ),
                            ],
                          ),
                        ),

                        ...entry.value.map((mk) {
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),

                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.menu_book),
                              ),

                              title: Text(
                                mk['nama_mk'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Text(
                                "${mk['kode_mk']} • ${mk['sks']} SKS",
                              ),

                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: getWarnaStatus(mk['status']),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  mk['status'].toUpperCase(),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
