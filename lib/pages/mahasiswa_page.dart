import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'edit_profil_page.dart';
import 'ganti_akun_page.dart';
import 'login_page.dart';
import 'KrsPage.dart';
import 'khs_page.dart';
import 'keuangan_mahasiswa_page.dart';
import 'jadwal_mahasiswa_page.dart';

class MahasiswaPage extends StatefulWidget {
  final String nim;

  const MahasiswaPage({super.key, required this.nim});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  Map data = {};

  Future getData() async {
    try {
      final response = await http.get(
        Uri.parse(
          "http://192.168.18.57/flutter_api/get_user_by_nim.php?nim=${widget.nim}",
        ),
      );
      setState(() {
        data = jsonDecode(response.body);
      });
    } catch (e) {
      print("ERROR GET DATA = $e");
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
        backgroundColor: Colors.indigo,
        title: const Text(
          "Halaman Mahasiswa",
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

          IconButton(
            tooltip: "Logout",
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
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
          : Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    elevation: 12,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(25),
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
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KrsPage(
                                        nim: widget.nim,
                                        nama: data['nama'],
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
                                        "KRS",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KhsPage(
                                        nim: widget.nim,
                                        nama: data['nama'],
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
                                        Icons.school,
                                        size: 50,
                                        color: Colors.green,
                                      ),

                                      SizedBox(height: 10),

                                      Text(
                                        "KHS",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          JadwalMahasiswaPage(nim: widget.nim),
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
                                        Icons.calendar_month,
                                        size: 50,
                                        color: Colors.orange,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        "JADWAL",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => KeuanganMahasiswaPage(
                                        nim: widget.nim,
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
                                        Icons.payments,
                                        size: 50,
                                        color: Colors.green,
                                      ),

                                      SizedBox(height: 10),

                                      Text(
                                        "Keuangan",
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

                          const SizedBox(height: 30),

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
                            data['nama'],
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

                          itemProfil("NIM", data['nim'] ?? "-", Icons.badge),

                          itemProfil(
                            "Jurusan",
                            data['jurusan'] ?? "-",
                            Icons.school,
                          ),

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
                                heroTag: "edit",
                                mini: true,
                                backgroundColor: Colors.orange,
                                child: const Icon(Icons.edit),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditProfilPage(dataUser: data),
                                    ),
                                  );

                                  getData();
                                },
                              ),

                              const SizedBox(width: 15),

                              FloatingActionButton(
                                heroTag: "akun",
                                mini: true,
                                backgroundColor: Colors.green,
                                child: const Icon(Icons.lock_reset),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          GantiAkunPage(nim: data['nim']),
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
                ),
              ),
            ),
    );
  }
}
