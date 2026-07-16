import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class KhsPage extends StatefulWidget {
  final String nim;
  final String nama;

  const KhsPage({super.key, required this.nim, required this.nama});

  @override
  State<KhsPage> createState() => _KhsPageState();
}

class _KhsPageState extends State<KhsPage> {
  List data = [];
  List ipsSemester = [];

  double ipk = 0;
  int totalSks = 0;

  Map<String, List> kelompokSemester() {
    Map<String, List> hasil = {};
    for (var item in data) {
      String semester = item['semester'].toString();
      if (!hasil.containsKey(semester)) {
        hasil[semester] = [];
      }
      hasil[semester]!.add(item);
    }
    return hasil;
  }

  Future getData() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_khs_mahasiswa.php?nim=${widget.nim}",
      ),
    );

    setState(() {
      data = jsonDecode(response.body);
    });
  }

  Future getIpsSemester() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_ips_semester.php?nim=${widget.nim}",
      ),
    );

    setState(() {
      ipsSemester = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
    getIpk();
    getIpsSemester();
  }

  Future getIpk() async {
    final response = await http.get(
      Uri.parse(
        "http://192.168.18.57/flutter_api/get_ipk_mahasiswa.php?nim=${widget.nim}",
      ),
    );

    var hasil = jsonDecode(response.body);

    setState(() {
      ipk = double.parse(hasil['ipk'].toString());

      totalSks = int.parse(hasil['total_sks'].toString());
    });
  }

  Future<void> cetakPdf(String semester, List mataKuliah, Map ipsData) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  "KARTU HASIL STUDI",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),
                pw.Text("Nama           : ${widget.nama}"),
                pw.Text("NIM            : ${widget.nim}"),
                pw.Text("Semester       : $semester"),

                pw.Text(
                  "Tanggal Cetak  : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                ),

                pw.Divider(),

                pw.SizedBox(height: 10),

                pw.SizedBox(height: 10),

                pw.Text("IPS : ${ipsData['ips']}"),

                pw.Text("Total SKS : ${ipsData['total_sks']}"),

                pw.SizedBox(height: 20),

                pw.SizedBox(height: 20),

                pw.Table.fromTextArray(
                  headers: const [
                    "No",
                    "Kode",
                    "Mata Kuliah",
                    "Nilai",
                    "Grade",
                  ],
                  data: List.generate(mataKuliah.length, (index) {
                    final mk = mataKuliah[index];

                    return [
                      "${index + 1}",
                      mk['kode_mk'],
                      mk['nama_mk'],
                      mk['nilai_akhir'].toString(),
                      mk['grade'],
                    ];
                  }),
                ),

                pw.SizedBox(height: 20),

                pw.Text(
                  "IPS Semester : ${ipsData['ips']}",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),

                pw.Text(
                  "Total SKS Semester : ${ipsData['total_sks']}",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),

                pw.SizedBox(height: 10),

                pw.Text(
                  "IPK Keseluruhan : ${ipk.toStringAsFixed(2)}",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                pw.Text(
                  "Total SKS Lulus : $totalSks",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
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
          "Kartu Hasil Studi",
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

      body: data.isEmpty
          ? const Center(child: Text("Belum ada nilai"))
          : ListView(
              children: [
                // ================= IPK =================
                Card(
                  margin: const EdgeInsets.all(10),
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "IPK Mahasiswa",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          ipk.toStringAsFixed(2),
                          style: const TextStyle(
                            fontSize: 35,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "Total SKS : $totalSks",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),

                Builder(
                  builder: (context) {
                    final semesterData = kelompokSemester();

                    return Column(
                      children: semesterData.entries.map((entry) {
                        final ips = ipsSemester.firstWhere(
                          (e) => e['semester'].toString() == entry.key,
                          orElse: () => {"ips": 0, "total_sks": 0},
                        );

                        return Card(
                          margin: const EdgeInsets.all(10),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Semester ${entry.key}",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    ElevatedButton.icon(
                                      onPressed: () {
                                        cetakPdf(
                                          entry.key.toString(),
                                          entry.value,
                                          ips,
                                        );
                                      },
                                      icon: const Icon(Icons.picture_as_pdf),
                                      label: const Text("PDF"),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  "IPS : ${ips['ips']}    |    SKS : ${ips['total_sks']}",
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const Divider(),

                                ...entry.value.map((mk) {
                                  return Card(
                                    color: Colors.grey.shade100,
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

                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Nilai Akhir : ${mk['nilai_akhir']}",
                                          ),

                                          Text(
                                            "Grade : ${mk['grade']}",
                                            style: TextStyle(
                                              color: mk['grade'] == "A"
                                                  ? Colors.green
                                                  : mk['grade'] == "B"
                                                  ? Colors.blue
                                                  : mk['grade'] == "C"
                                                  ? Colors.orange
                                                  : Colors.red,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
