import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AccountInfoPage extends StatefulWidget {
  const AccountInfoPage({super.key});

  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends State<AccountInfoPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  
  // Controller untuk Ganti Password
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();

  bool _isLoading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');
    if (_userId == null) return;

    final url = Uri.parse('http://10.0.2.2/arsenal_api/get_user.php?id=$_userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _usernameController.text = data['username'] ?? "";
          _emailController.text = data['email'] ?? "";
          _ageController.text = data['age'] != null ? data['age'].toString() : "";
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  // Fungsi Simpan Profil (Nama, Email, Umur)
  Future<void> _saveProfile() async {
    final url = Uri.parse('http://10.0.2.2/arsenal_api/update_profile.php');
    try {
      final response = await http.post(url, body: {
        'id': _userId.toString(),
        'username': _usernameController.text,
        'email': _emailController.text,
        'age': _ageController.text,
      });

      print("Response Body: ${response.body}"); // Cek ini di Terminal Run

      final data = jsonDecode(response.body);

      if (data['message'] == 'Success') {
         // Simpan username baru ke SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', _usernameController.text);
        
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated!"), backgroundColor: Colors.green));
      } else {
        // TAMPILKAN ERROR DARI PHP (PENTING!)
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Gagal Update"), backgroundColor: Colors.red)
        );
      }
    } catch (e) {
      // TAMPILKAN ERROR KONEKSI/JSON
      print("Error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)
      );
    }
  }

  // Fungsi Ganti Password
  Future<void> _changePassword() async {
    if (_oldPassController.text.isEmpty || _newPassController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Isi password lama dan baru!")));
      return;
    }

    final url = Uri.parse('http://10.0.2.2/arsenal_api/change_password.php');
    try {
      final response = await http.post(url, body: {
        'id': _userId.toString(),
        'old_password': _oldPassController.text,
        'new_password': _newPassController.text,
      });

      final data = jsonDecode(response.body);
      if (data['message'] == 'Success') {
        _oldPassController.clear();
        _newPassController.clear();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password Berhasil Diganti!"), backgroundColor: Colors.green));
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message']), backgroundColor: Colors.red));
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2838),
      appBar: AppBar(
        title: const Text("Account Information", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF171A21),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("PERSONAL DETAILS", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildInput(_usernameController, "Username", Icons.person),
                const SizedBox(height: 10),
                _buildInput(_emailController, "Email Address", Icons.email),
                const SizedBox(height: 10),
                _buildInput(_ageController, "Age", Icons.calendar_today, isNumber: true),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                    child: const Text("SAVE DETAILS", style: TextStyle(color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 40),
                const Divider(color: Colors.white24),
                const SizedBox(height: 20),

                const Text("SECURITY (CHANGE PASSWORD)", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _buildInput(_oldPassController, "Old Password", Icons.lock_outline, isPassword: true),
                const SizedBox(height: 10),
                _buildInput(_newPassController, "New Password", Icons.lock, isPassword: true),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _changePassword,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text("UPDATE PASSWORD", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, IconData icon, {bool isPassword = false, bool isNumber = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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