import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GameDetailPage extends StatefulWidget {
  final String title;
  final String imageUrl;
  final String price;
  final String description;
  final List<String> features;
  
  // DATA BARU:
  final String platforms;    // Contoh: "PS5, PC"
  final String requirements; // Contoh: "OS: Windows 10..."

  const GameDetailPage({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.description,
    required this.features,
    required this.platforms,    // Wajib diisi
    required this.requirements, // Wajib diisi
  });

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  bool _isProcessing = false;

  void _showBuyConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Konfirmasi Pembelian", style: TextStyle(color: Colors.white)),
        content: Text("Beli ${widget.title} seharga ${widget.price}?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () { Navigator.pop(ctx); _addToCart(); },
            child: const Text("Beli Sekarang", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCart() async {
    setState(() => _isProcessing = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('user_id');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sesi habis, login ulang!")));
      setState(() => _isProcessing = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2/arsenal_api/add_to_cart.php'), 
        body: {
          "user_id": userId.toString(),
          "game_title": widget.title,
          "price": widget.price,
          "image_url": widget.imageUrl,
        }
      );

      if (response.statusCode == 200) {
         if (response.body.contains("Berhasil")) {
             _showSuccessSnackBar("Berhasil dibeli! Cek Library.");
          } else {
             try {
                final data = jsonDecode(response.body);
                _showErrorSnackBar(data['message']);
             } catch(_) {
                _showErrorSnackBar(response.body);
             }
          }
      }
    } catch (e) {
      _showErrorSnackBar("Error: $e");
    } finally {
      if(mounted) setState(() => _isProcessing = false);
    }
  }

  void _showSuccessSnackBar(String msg) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }
  void _showErrorSnackBar(String msg) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    // Memecah string platform menjadi list agar bisa dibuat Chip
    List<String> platformList = widget.platforms.split(',').map((e) => e.trim()).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: const Color(0xFF121212),
            leading: IconButton(
              icon: const CircleAvatar(backgroundColor: Colors.black54, child: Icon(Icons.arrow_back, color: Colors.white)),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                widget.imageUrl, 
                fit: BoxFit.cover,
                errorBuilder: (_,__,___) => Container(color: Colors.grey[900]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // JUDUL
                  Text(widget.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 16),
                  
                  // PLATFORMS (Yang kamu maksud "Padding Centang" / Support)
                  const Text("PLATFORMS", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    children: platformList.map((plat) => Chip(
                      label: Text(plat, style: const TextStyle(fontSize: 11, color: Colors.white)),
                      backgroundColor: const Color(0xFF2A475E), // Warna beda dikit biar keren
                      side: BorderSide.none,
                      avatar: const Icon(Icons.gamepad, size: 14, color: Colors.blueAccent), // Ikon Gamepad
                    )).toList(),
                  ),

                  const SizedBox(height: 15),

                  // FEATURES (Genre)
                 // Cari text "GENRE / FEATURES"
                const Text("GENRE / FEATURES", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),

                // GANTI WRAP DI BAWAHNYA DENGAN INI:
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: widget.features.map((feature) => Chip(
                    label: Text(
                      feature.trim(), // Hapus spasi jika ada
                      style: const TextStyle(fontSize: 11, color: Colors.white) // Tulisan Putih
                    ),
                    backgroundColor: const Color(0xFF2A475E), // BACKGROUND BIRU TUA (Biar kontras)
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Colors.white12)
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    avatar: const Icon(Icons.check_circle, size: 14, color: Colors.greenAccent),
                  )).toList(),
                ),
                  
                  const SizedBox(height: 25),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 15),

                  // DESKRIPSI
                  const Text("ABOUT THIS GAME", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(widget.description, style: const TextStyle(color: Colors.white70, height: 1.5)),

                  const SizedBox(height: 25),

                  // SYSTEM REQUIREMENTS (Specs)
                  const Text("SYSTEM REQUIREMENTS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white10)
                    ),
                    child: Text(
                      widget.requirements, // Data dari database
                      style: const TextStyle(color: Colors.grey, fontFamily: 'monospace', height: 1.4),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Price:", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(widget.price, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 20)),
              ],
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _showBuyConfirmation,
              icon: _isProcessing 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : const Icon(Icons.shopping_cart),
              label: Text(_isProcessing ? "PROCESSING..." : "BUY NOW", style: const TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}