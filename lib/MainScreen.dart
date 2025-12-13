import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'HomePage.dart';
import 'LibraryPage.dart';
import 'ProfilePage.dart';
import 'SearchPage.dart'; // Pastikan file ini ada
import 'LoginPage.dart';  // Untuk fitur Logout di Drawer

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>(); // Kunci untuk kontrol Drawer

  // Variabel untuk data di Drawer
  String _username = "Loading...";
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Ambil nama user untuk ditampilkan di Drawer
  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Guest";
    });
  }

  final List<Widget> _pages = const [
    HomePage(),
    LibraryPage(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // --- LOGOUT LOGIC ---
  Future<void> _logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (context) => const LoginPage()), 
      (route) => false
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // Pasang kunci di sini
      backgroundColor: const Color(0xFF1B2838),
      
      // --- SIDE MENU (DRAWER) ---
      drawer: Drawer(
        backgroundColor: const Color(0xFF171A21),
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF2A475E)),
              accountName: Text(_username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              accountEmail: const Text("Verified Account", style: TextStyle(color: Colors.greenAccent)),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.person, size: 40, color: Colors.white),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.store, color: Colors.white70),
              title: const Text("Store", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context); // Tutup drawer
                setState(() => _selectedIndex = 0); // Pindah ke Home
              },
            ),
            ListTile(
              leading: const Icon(Icons.grid_view, color: Colors.white70),
              title: const Text("Library", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 1);
              },
            ),
             ListTile(
              leading: const Icon(Icons.person, color: Colors.white70),
              title: const Text("Profile", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 2);
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text("Log Out", style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),

      body: Stack(
        children: [
          // Content Halaman
          _pages[_selectedIndex],
          
          // --- TOP BAR OVERLAY ---
          Positioned(
            top: 0, left: 0, right: 0, 
            child: CustomTopBar(
              // Kirim fungsi untuk membuka drawer
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            )
          ),
        ],
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF171A21),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Store"),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "Library"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"), // Ganti Menu jadi Profile biar tidak bingung
        ],
      ),
    );
  }
}

/// --- WIDGET TOP BAR ---
class CustomTopBar extends StatelessWidget {
  final VoidCallback onMenuTap; // Callback untuk tombol menu

  const CustomTopBar({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: const BoxDecoration(
          color: Color(0xFF171A21), // Warna Background TopBar
          border: Border(bottom: BorderSide(color: Color(0xFF2A475E), width: 1)),
          boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3))]
        ),
        child: Row(
          children: [
            // 1. TOMBOL MENU (Buka Drawer)
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu),
              color: Colors.white70,
              tooltip: "Open Menu",
            ),
            const SizedBox(width: 8),
            
            // 2. SEARCH BAR (Bisa Diklik)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  // Navigasi ke Halaman Search
                  Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (context) => const SearchPage())
                  );
                },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF23272A), // Warna kolom search
                    borderRadius: BorderRadius.circular(20), // Lebih bulat
                    border: Border.all(color: Colors.white10)
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, size: 20, color: Colors.white54),
                      SizedBox(width: 10),
                      Text(
                        "Search games...",
                        style: TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            // 3. AVATAR KECIL (Hiasan)
            const CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}