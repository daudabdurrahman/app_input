import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ganti_akun_dosen_page.dart';
import 'login_page.dart';
import 'edit_dosen_page.dart';
import 'list_mahasiswa_dosen_page.dart';
import 'jadwal_dosen_page.dart';

class DosenPage extends StatefulWidget {
  final String id;

  const DosenPage({super.key, required this.id});

  @override
  State<DosenPage> createState() => _DosenPageState();
}

class _DosenPageState extends State<DosenPage> {
  Map data = {};

  Future getData() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.18.57/flutter_api/get_user_by_id.php?id=${widget.id}",
        ),
      );

      setState(() {
        data = jsonDecode(response.body);
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Widget itemProfil(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.blue.shade100,
            child: Icon(icon, color: Colors.blue),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: const Color(0xff3F51B5),

        title: const Text(
          "Halaman Dosen",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        actions: [
          const Row(
            children: [
              Icon(Icons.circle, color: Colors.green, size: 12),
              SizedBox(width: 5),
              Text("Online", style: TextStyle(color: Colors.white)),
              SizedBox(width: 15),
            ],
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),

            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),

          const SizedBox(width: 10),
        ],
      ),

      body: data.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 1.2,
                      children: [
                        //jadwal
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    JadwalDosenPage(dosenId: widget.id),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 50,
                                  color: Colors.orange,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "Jadwal",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),

                        //Nilai
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ListMahasiswaDosenPage(
                                  dosenId: int.parse(widget.id),
                                ),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.assignment,
                                  size: 50,
                                  color: Colors.blue,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "Input Nilai",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Card(
                      elevation: 12,
                      child: Padding(
                        padding: const EdgeInsets.all(25),
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 55,
                              backgroundColor: Colors.blue,

                              child: Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 20),

                            Text(
                              data['nama'] ?? "-",

                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              data['role'].toString().toUpperCase(),

                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 15,
                              ),
                            ),

                            const Divider(height: 40),

                            itemProfil(
                              "Alamat",
                              data['alamat'] ?? "-",
                              Icons.location_on,
                            ),

                            itemProfil(
                              "Status",
                              data['role'] ?? "-",
                              Icons.verified_user,
                            ),

                            const SizedBox(height: 30),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,

                              children: [
                                FloatingActionButton(
                                  heroTag: "edit_dosen",

                                  mini: true,

                                  backgroundColor: Colors.orange,

                                  child: const Icon(Icons.edit),

                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditDosenPage(dataUser: data),
                                      ),
                                    );

                                    getData();
                                  },
                                ),

                                const SizedBox(width: 15),

                                FloatingActionButton(
                                  heroTag: "akun_dosen",

                                  mini: true,

                                  backgroundColor: Colors.green,

                                  child: const Icon(Icons.lock_reset),

                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => GantiAkunDosenPage(
                                          usernameLama: data['username'],
                                        ),
                                      ),
                                    );

                                    getData();
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
