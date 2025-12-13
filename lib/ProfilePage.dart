import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'LoginPage.dart';
import 'PurchaseHistoryPage.dart';
import 'SettingsPage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController _nameController = TextEditingController();
  String _email = "Loading...";
  String _saldo = "Rp 0";
  String _age = ""; // Variabel Umur
  bool _isLoading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  // 1. Ambil Data User
  Future<void> _fetchUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');

    if (_userId == null) return;

    final url = Uri.parse('http://10.0.2.2/arsenal_api/get_user.php?id=$_userId');
    
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _nameController.text = data['username'] ?? "Player";
            _email = data['email'] ?? "email@arsenal.com";
            _saldo = data['saldo'] ?? "Rp 0";
            
            // Logika menampilkan umur
            _age = (data['age'] != null && data['age'].toString() != "0") 
                ? "${data['age']} Years Old" 
                : "Age not set";
            
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error Profile: $e");
    }
  }

  // 2. Update Username
  Future<void> _updateUsername() async {
    if (_userId == null) return;

    final url = Uri.parse('http://10.0.2.2/arsenal_api/update_profile.php');
    try {
      final response = await http.post(url, body: {
        'id': _userId.toString(),
        'username': _nameController.text,
      });

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username updated successfully!"), backgroundColor: Colors.green),
        );
        FocusScope.of(context).unfocus(); 
      }
    } catch (e) {
      print("Error Update: $e");
    }
  }

  // 3. Fungsi Navigasi Helper
  void _navigateTo(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  // 4. Logout
  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Log Out", style: TextStyle(color: Colors.white)),
        content: const Text("Are you sure you want to exit?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop(); 
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear(); 

              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context, 
                MaterialPageRoute(builder: (context) => const LoginPage()), 
                (route) => false 
              );
            },
            child: const Text("Yes, Log Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2838),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    // Avatar
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5))]
                      ),
                      child: const CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.blueAccent,
                        child: Icon(Icons.person, size: 60, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                    
                    // Email
                    Text(_email, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                    
                    const SizedBox(height: 5),
                    
                    // --- UPDATE: MENAMPILKAN UMUR DISINI ---
                    Text(
                      _age, 
                      style: const TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.bold)
                    ),
                    
                    const SizedBox(height: 10),
                    
                    // Username Input
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IntrinsicWidth(
                          child: TextField(
                            controller: _nameController,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1),
                            decoration: const InputDecoration(
                              border: InputBorder.none, 
                              hintText: "Username",
                              hintStyle: TextStyle(color: Colors.white24),
                              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)), 
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.transparent)),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _updateUsername,
                          icon: const Icon(Icons.check_circle, color: Colors.blueAccent, size: 24),
                          tooltip: "Save Username",
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    
                    // Wallet Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF2A475E), Color(0xFF1B2838)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(children: [Icon(Icons.account_balance_wallet, color: Colors.lightBlueAccent, size: 28), SizedBox(width: 12), Text("Wallet Balance", style: TextStyle(color: Colors.white70, fontSize: 16))]),
                          Text(_saldo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    const Divider(color: Colors.white10),
                    
                    // MENU ITEMS
                    _buildMenuItem(Icons.settings, "Settings", () => _navigateTo(const SettingsPage())),
                    
                    _buildMenuItem(Icons.history, "Purchase History", () => _navigateTo(const PurchaseHistoryPage())),
                    
                    _buildMenuItem(Icons.help_outline, "Support", () {
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fitur Support segera hadir!")));
                    }),
                    
                    const SizedBox(height: 20),
                    
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.redAccent),
                      title: const Text("Log Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      onTap: _confirmLogout,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.white24),
      onTap: onTap,
    );
  }
}