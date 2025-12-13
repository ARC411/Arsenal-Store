import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Import ini untuk ambil Username
import 'GameDetailPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variabel penampung data
  List _recommendedGames = [];
  List _becauseYouPlayed = [];
  bool _isLoading = true;
  String _errorMessage = '';
  
  // Variabel Username Dinamis
  String _username = "Gamer"; 

  @override
  void initState() {
    super.initState();
    _loadUsername(); // Ambil nama user
    _fetchGames();   // Ambil game
  }

  // 1. Ambil Username dari Login
  Future<void> _loadUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? "Gamer";
    });
  }

  // 2. Ambil Data Game dari Database
  Future<void> _fetchGames() async {
    final url = Uri.parse('http://10.0.2.2/arsenal_api/get_games.php');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List allGames = jsonDecode(response.body);
        
        if (mounted) {
          setState(() {
            _recommendedGames = allGames.where((g) => g['category'] == 'RECOMMENDED').toList();
            _becauseYouPlayed = allGames.where((g) => g['category'] == 'BECAUSE_YOU_PLAYED').toList();
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = "Server Error: ${response.statusCode}";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Gagal Koneksi. Pastikan Laragon Nyala!";
        _isLoading = false;
      });
      print("Error Fetching: $e");
    }
  }

  // 3. LOGIC NAVIGASI KE DETAIL (SUDAH DI-UPDATE)
  void _navigateToDetail(Map game) {
    // Ambil string features, description, dll. Handle jika null.
    String featureString = game['features'] ?? "Single-player";
    String descString = game['description'] ?? "No description available.";
    String platformString = game['platforms'] ?? "PC, Console";
    String reqString = game['requirements'] ?? "Standard System Requirements.";

    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => GameDetailPage(
          title: game['title'],
          imageUrl: game['image_url'],
          price: game['price'] ?? "Free",
          features: featureString.split(','), // String dipecah jadi List
          
          // KIRIM DATA TAMBAHAN KE DETAIL PAGE:
          description: descString,
          platforms: platformString,
          requirements: reqString,
        )
      )
    );
  }

  // WIDGET 1: BANNER PROMO (Manual Data tapi Format Baru)
  Widget _buildPromoBanner() {
    return GestureDetector(
      onTap: () {
        // Banner promo manual (Hogwarts Legacy)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const GameDetailPage(
              title: "Hogwarts Legacy",
              imageUrl: "https://cdn.cloudflare.steamstatic.com/steam/apps/990080/header.jpg",
              price: "Rp 899.000",
              features: ['Open World', 'Magic', 'RPG', 'Single-player'],
              // Data Manual Tambahan:
              description: "Hogwarts Legacy is an immersive, open-world action RPG set in the world first introduced in the Harry Potter books. For the first time, experience Hogwarts in the 1800s.",
              platforms: "PS5, Xbox, PC",
              requirements: "MINIMUM:\nOS: Windows 10\nProcessor: Intel Core i5-6600\nMemory: 16 GB RAM\nGraphics: NVIDIA GeForce GTX 960 4GB",
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 200, 
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                "https://cdn.cloudflare.steamstatic.com/steam/apps/990080/header.jpg",
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.grey[800], child: const Icon(Icons.error)),
              ),
              // Gradient Gelap di bawah banner biar tulisan kebaca
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  ),
                ),
              ),
              const Positioned(
                bottom: 12, left: 12,
                child: Text(
                  "SPECIAL PROMO: HOGWARTS LEGACY",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET 2: LIST GAME HORIZONTAL
  Widget _horizontalSection(String title, List games) {
    if (games.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
              const Icon(Icons.arrow_forward, size: 18, color: Colors.white54),
            ],
          ),
        ),
        SizedBox(
          height: 240, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: games.length,
            physics: const BouncingScrollPhysics(), 
            itemBuilder: (context, index) {
              final game = games[index]; 
              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 12, bottom: 5), 
                child: Card(
                  color: const Color(0xFF1E1E1E), // Warna Kartu Gelap
                  elevation: 4, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  clipBehavior: Clip.antiAlias, 
                  child: InkWell( 
                    onTap: () => _navigateToDetail(game), // Panggil fungsi navigasi
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 140,
                          width: double.infinity,
                          child: Image.network(
                            game['image_url'],
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, st) => Container(color: Colors.grey[800], child: const Icon(Icons.broken_image, color: Colors.white)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                game['title'], 
                                maxLines: 2, 
                                overflow: TextOverflow.ellipsis, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)
                              ),
                              const SizedBox(height: 4),
                              Text(
                                game['price'], 
                                style: const TextStyle(fontSize: 12, color: Colors.greenAccent, fontWeight: FontWeight.bold)
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Background Gelap Utama
      body: SafeArea(
        child: _isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : _errorMessage.isNotEmpty
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, size: 50, color: Colors.red),
                      const SizedBox(height: 10),
                      Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
                      const SizedBox(height: 10),
                      ElevatedButton(onPressed: _fetchGames, child: const Text("Coba Lagi"))
                    ],
                  ))
                : ListView(
                    // Padding atas 80 agar tidak tertutup Search Bar di MainScreen
                    padding: const EdgeInsets.fromLTRB(16, 80, 16, 20),
                    children: [
                      // USERNAME SUDAH DINAMIS
                      Text(
                        "Welcome Back, $_username!",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 20),
                      _buildPromoBanner(),
                      const SizedBox(height: 24),
                      _horizontalSection("RECOMMENDED FOR YOU", _recommendedGames),
                      const SizedBox(height: 10),
                      _horizontalSection("BECAUSE YOU PLAYED NFS", _becauseYouPlayed),
                    ],
                  ),
      ),
    );
  }
}