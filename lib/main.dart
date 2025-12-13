import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'MainScreen.dart';
import 'LoginPage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Logic cek status login
  bool _isChecked = false;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Cek apakah ada data user_id yang tersimpan
    bool hasUser = prefs.containsKey('user_id');
    
    setState(() {
      _isLoggedIn = hasUser;
      _isChecked = true; // Selesai mengecek
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan layar kosong sebentar saat sedang mengecek login (Splash)
    if (!_isChecked) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFF1B2838),
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'Arsenal Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Jika sudah login ke MainScreen, jika belum ke LoginPage
      home: _isLoggedIn ? const MainScreen() : const LoginPage(),
    );
  }
}