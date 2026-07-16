import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'tambah_mata_kuliah_page.dart';
import 'edit_mata_kuliah_page.dart';

class ListMataKuliahPage extends StatefulWidget {
  const ListMataKuliahPage({super.key});

  @override
  State<ListMataKuliahPage> createState() => _ListMataKuliahPageState();
}

class _ListMataKuliahPageState extends State<ListMataKuliahPage> {
  List data = [];

  Map<String, List> kelompokSemester() {
    Map<String, List> hasil = {};

    for (var mk in data) {
      String semester = mk['semester'].toString();

      if (!hasil.containsKey(semester)) {
        hasil[semester] = [];
      }

      hasil[semester]!.add(mk);
    }

    return hasil;
  }

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_mata_kuliah.php"),
    );

    print(response.body);

    if (response.statusCode == 200) {
      setState(() {
        data = jsonDecode(response.body);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future hapusData(String id) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/delete_mata_kuliah.php"),
      body: {"id": id},
    );

    var dataResponse = jsonDecode(response.body);

    if (dataResponse["success"] == true) {
      getData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mata kuliah berhasil dihapus")),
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
          "Mata Kuliah",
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
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: kelompokSemester().entries.map((entry) {
                String semester = entry.key;
                List daftarMK = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: const Color.fromARGB(255, 204, 198, 198),
                      child: Text(
                        "SEMESTER $semester",
                        style: const TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),

                    ...daftarMK.map((mk) {
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),

                        child: ListTile(
                          title: Text(
                            "${mk['kode_mk']} - ${mk['nama_mk']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${mk['sks']} SKS"),
                              Text("Dosen : ${mk['nama_dosen'] ?? '-'}"),
                            ],
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditMataKuliahPage(dataMK: mk),
                                    ),
                                  );

                                  getData();
                                },
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) {
                                      return AlertDialog(
                                        title: const Text("Konfirmasi"),
                                        content: const Text(
                                          "Yakin ingin menghapus mata kuliah ini?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text("Batal"),
                                          ),

                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);

                                              hapusData(mk['id'].toString());
                                            },
                                            child: const Text("Hapus"),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 10),
                  ],
                );
              }).toList(),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TambahMataKuliahPage(),
            ),
          ).then((value) {
            getData(); // refresh data setelah kembali dari halaman tambah
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
