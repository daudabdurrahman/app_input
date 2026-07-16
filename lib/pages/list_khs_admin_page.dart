import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'tambah_nilai_page.dart';
import 'edit_nilai_page.dart';

class ListKhsAdminPage extends StatefulWidget {
  const ListKhsAdminPage({super.key});

  @override
  State<ListKhsAdminPage> createState() => _ListKhsAdminPageState();
}

class _ListKhsAdminPageState extends State<ListKhsAdminPage> {
  List data = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_khs_admin.php"),
    );

    setState(() {
      data = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    Map<int, List> groupedData = {};

    for (var item in data) {
      int semester = int.parse(item['semester'].toString());

      if (!groupedData.containsKey(semester)) {
        groupedData[semester] = [];
      }

      groupedData[semester]!.add(item);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Nilai Mahasiswa",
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

      body: ListView(
        children: groupedData.entries.map((entry) {
          int semester = entry.key;
          List semesterData = entry.value;

          return Card(
            margin: const EdgeInsets.all(10),

            child: Padding(
              padding: const EdgeInsets.all(10),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    "SEMESTER $semester",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Divider(),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("NIM")),
                        DataColumn(label: Text("Nama")),
                        DataColumn(label: Text("Mata Kuliah")),
                        DataColumn(label: Text("Tugas")),
                        DataColumn(label: Text("UTS")),
                        DataColumn(label: Text("UAS")),
                        DataColumn(label: Text("Nilai")),
                        DataColumn(label: Text("Grade")),
                        DataColumn(label: Text("Aksi")),
                      ],

                      rows: semesterData.map<DataRow>((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item['nim'])),
                            DataCell(Text(item['nama'])),
                            DataCell(Text(item['nama_mk'])),
                            DataCell(Text(item['tugas'].toString())),
                            DataCell(Text(item['uts'].toString())),
                            DataCell(Text(item['uas'].toString())),
                            DataCell(Text(item['nilai_akhir'].toString())),
                            DataCell(Text(item['grade'])),

                            DataCell(
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () async {
                                  final hasil = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditNilaiPage(dataNilai: item),
                                    ),
                                  );

                                  if (hasil == true) {
                                    getData();
                                  }
                                },
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),

        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahNilaiPage()),
          );

          if (hasil == true) {
            getData();
          }
        },
      ),
    );
  }
}
