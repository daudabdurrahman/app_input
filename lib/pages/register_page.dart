import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // BASE URL
  static const String baseUrl = "http://192.168.18.57/flutter_api/";

  // CONTROLLER
  final TextEditingController nama = TextEditingController();
  final TextEditingController username = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController nim = TextEditingController();

  // VARIABLE
  bool apiConnected = false;
  bool isLoading = false;

  String selectedRole = "mahasiswa";
  Timer? timer;

  // CLEAR FORM
  void clearRegister() {
    nim.clear();
    nama.clear();
    username.clear();
    password.clear();
  }

  // CEK STATUS API DAN NIM
  Future<bool> checkStatusApi() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}cek_koneksi.php"));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        bool status = data["status"] == true;

        if (mounted) {
          setState(() {
            apiConnected = status;
          });
        }

        return status;
      }

      if (mounted) {
        setState(() {
          apiConnected = false;
        });
      }

      return false;
    } catch (e) {
      if (mounted) {
        setState(() {
          apiConnected = false;
        });
      }

      return false;
    }
  }

  // REGISTER
  Future register() async {
    // VALIDASI

    if (nama.text.trim().isEmpty ||
        username.text.trim().isEmpty ||
        password.text.trim().isEmpty ||
        (selectedRole == "mahasiswa" && nim.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua data wajib diisi"),

          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    // CEK API
    bool apiAktif = await checkStatusApi();

    if (!apiAktif) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Koneksi API Terputus"),

          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${baseUrl}register.php"),

        body: {
          "nim": nim.text,
          "nama": nama.text,
          "username": username.text,
          "password": password.text,
          "role": selectedRole,
        },
      );

      var data = jsonDecode(response.body);

      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: Colors.green,
          ),
        );

        clearRegister();

        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pop(context);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"]), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error : $e"), backgroundColor: Colors.red),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // INIT STATE
  @override
  void initState() {
    super.initState();

    checkStatusApi();

    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      checkStatusApi();
    });
  }

  // DISPOSE
  @override
  void dispose() {
    timer?.cancel();

    nim.dispose();
    nama.dispose();
    username.dispose();
    password.dispose();

    super.dispose();
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,

            end: Alignment.bottomRight,

            colors: [Colors.indigo, Colors.blue],
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 15,

              margin: const EdgeInsets.all(20),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Padding(
                padding: const EdgeInsets.all(25),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    const Icon(
                      Icons.person_add,
                      size: 80,
                      color: Colors.indigo,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "REGISTER",

                      style: TextStyle(
                        fontSize: 24,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 15,
                          color: apiConnected ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 5),
                        Text(apiConnected ? "API Online" : "API Offline"),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (selectedRole == "mahasiswa") ...[
                      TextField(
                        controller: nim,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "NIM",
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    TextField(
                      controller: nama,
                      decoration: const InputDecoration(
                        labelText: "Nama",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: username,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.account_circle),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Password",
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(
                        labelText: "Role",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      items: const [
                        DropdownMenuItem(value: "admin", child: Text("Admin")),
                        DropdownMenuItem(value: "dosen", child: Text("Dosen")),
                        DropdownMenuItem(
                          value: "mahasiswa",
                          child: Text("Mahasiswa"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : register,
                        icon: const Icon(Icons.save),
                        label: isLoading
                            ? const Text("MEMPROSES...")
                            : const Text("REGISTER"),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () {
                        clearRegister();

                        Navigator.pop(context);
                      },

                      child: const Text("Kembali ke Login"),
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
