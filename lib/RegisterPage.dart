import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    // Validasi Input Kosong
    if (_usernameController.text.isEmpty || 
        _emailController.text.isEmpty || 
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Isi semua data!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    // PENTING:
    // Gunakan '10.0.2.2' jika pakai Emulator Android Studio.
    // Gunakan IP Laptop (misal '192.168.1.X') jika pakai HP Fisik/USB Debugging.
    // Jangan pakai 'localhost'.
    final url = Uri.parse('http://10.0.2.2/arsenal_api/register.php');

    try {
      print("Mencoba connect ke: $url"); // Debugging 1

      final response = await http.post(url, body: {
        "username": _usernameController.text,
        "email": _emailController.text,
        "password": _passwordController.text,
      });

      print("Response Status: ${response.statusCode}"); // Debugging 2
      print("Response Body: ${response.body}"); // Debugging 3 (Cek apakah HTML atau JSON)

      // Cek apakah server merespon OK (200)
      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          
          if (data['message'] == "Success") {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Berhasil Daftar! Silakan Login"), 
                backgroundColor: Colors.green
              ),
            );
            Navigator.pop(context); // Kembali ke halaman Login
          } else {
            // Error dari PHP (misal: Username sudah ada)
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'] ?? "Gagal Daftar"), backgroundColor: Colors.red),
            );
          }
        } catch (e) {
          // Error jika respons bukan JSON (misal HTML error)
          print("Error Decode JSON: $e");
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text("Format Error: Server tidak mengirim JSON. Cek Log."), backgroundColor: Colors.red),
          );
        }
      } else {
        // Error jika URL salah atau server error (404/500)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Server Error: ${response.statusCode}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      // Error Jaringan (Connection Refused / Cleartext traffic)
      print("ERROR KONEKSI: $e"); // Lihat ini di Terminal!
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal Koneksi: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2838),
      appBar: AppBar(
        title: const Text("Create Account", style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView( // Tambahkan Scroll agar tidak overflow keyboard
          child: Column(
            children: [
              _buildTextField(_usernameController, "Username", Icons.person),
              const SizedBox(height: 15),
              _buildTextField(_emailController, "Email", Icons.email),
              const SizedBox(height: 15),
              _buildTextField(_passwordController, "Password", Icons.lock, isObscure: true),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("DAFTAR SEKARANG", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isObscure = false}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF2A475E),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }
}