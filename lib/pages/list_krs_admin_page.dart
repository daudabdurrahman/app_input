import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ListKrsAdminPage extends StatefulWidget {
  const ListKrsAdminPage({super.key});

  @override
  State<ListKrsAdminPage> createState() => _ListKrsAdminPageState();
}

class _ListKrsAdminPageState extends State<ListKrsAdminPage> {
  List data = [];

  Future getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.18.57/flutter_api/get_krs_admin.php"),
    );
    print(response.body);
    setState(() {
      data = jsonDecode(response.body);
    });
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future approveKrs(String id) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/approve_krs.php"),
      body: {"id": id},
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      getData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("KRS berhasil disetujui"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future tolakKrs(String id) async {
    final response = await http.post(
      Uri.parse("http://192.168.18.57/flutter_api/tolak_krs.php"),
      body: {"id": id},
    );

    var hasil = jsonDecode(response.body);

    if (hasil["success"] == true) {
      getData();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("KRS berhasil ditolak"),
          backgroundColor: Colors.red,
        ),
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
          "Data KRS",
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

      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          bool showSemester = false;

          if (index == 0) {
            showSemester = true;
          } else {
            showSemester =
                data[index]['semester'] != data[index - 1]['semester'];
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Semester
              if (showSemester)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 10, left: 12, right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 204, 198, 198),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "SEMESTER ${data[index]['semester']}",
                    style: const TextStyle(
                      color: Color.fromARGB(255, 0, 0, 0),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              // Card KRS
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

                elevation: 5,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // Nama
                      Text(
                        data[index]['nama'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      // NIM
                      Text(
                        "NIM : ${data[index]['nim']}",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),

                      const Divider(height: 25),

                      // Mata Kuliah
                      Text(
                        data[index]['nama_mk'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "Semester ${data[index]['semester']} • "
                        "${data[index]['sks']} SKS",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),

                      const Divider(height: 25),

                      // Status
                      Row(
                        children: [
                          const Text(
                            "Status : ",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: data[index]['status'] == "disetujui"
                                  ? Colors.green.shade100
                                  : data[index]['status'] == "ditolak"
                                  ? Colors.red.shade100
                                  : Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              data[index]['status'].toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: data[index]['status'] == "disetujui"
                                    ? Colors.green
                                    : data[index]['status'] == "ditolak"
                                    ? Colors.red
                                    : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    data[index]['status'] == "disetujui"
                                    ? Colors.green.shade700
                                    : Colors.green,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 45),
                              ),

                              onPressed: () {
                                approveKrs(data[index]['id'].toString());
                              },

                              child: Text(
                                data[index]['status'] == "disetujui"
                                    ? "✓ DISETUJUI"
                                    : "SETUJUI",
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    data[index]['status'] == "ditolak"
                                    ? Colors.red.shade700
                                    : Colors.red,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 45),
                              ),

                              onPressed: () {
                                tolakKrs(data[index]['id'].toString());
                              },

                              child: Text(
                                data[index]['status'] == "ditolak"
                                    ? "✗ DITOLAK"
                                    : "TOLAK",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
