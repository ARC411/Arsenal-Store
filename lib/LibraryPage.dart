import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Wajib ada untuk ambil ID User

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List _myLibrary = [];
  bool _isLoading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _fetchLibrary();
  }

  // 1. Ambil Data Library (Hanya milik User yang login)
  Future<void> _fetchLibrary() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');

    if (_userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    // PENTING: Tambahkan ?user_id=... agar server tahu ini library siapa
    // Ganti 10.0.2.2 dengan IP Laptop jika pakai HP Asli
    final url = Uri.parse('http://10.0.2.2/arsenal_api/get_library.php?user_id=$_userId');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _myLibrary = jsonDecode(response.body);
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error Library: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 2. Dialog Konfirmasi Refund (Mencegah salah hapus)
  void _confirmRefund(String cartId, String gameTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Refund Game", style: TextStyle(color: Colors.white)),
        content: Text(
          "Apakah Anda yakin ingin refund '$gameTitle'?\nSaldo akan dikembalikan ke Wallet.", 
          style: const TextStyle(color: Colors.white70)
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(), // Tutup dialog
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Tutup dialog
              _deleteItem(cartId); // Eksekusi Hapus
            },
            child: const Text("Ya, Refund", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 3. Fungsi Hapus/Refund ke API
  Future<void> _deleteItem(String cartId) async {
    if (_userId == null) return;

    final url = Uri.parse('http://10.0.2.2/arsenal_api/delete_cart.php');
    
    try {
      await http.post(url, body: {
        'id': cartId,
        'user_id': _userId.toString() // PENTING: Kirim user_id buat refund saldo
      });
      
      _fetchLibrary(); // Refresh tampilan library setelah hapus
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Refund berhasil! Saldo telah dikembalikan."),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("Gagal hapus: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal refund: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 80, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "MY LIBRARY", 
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _myLibrary.isEmpty
                      ? const Center(
                          child: Text(
                            "Library Kosong. Beli game dulu!", 
                            style: TextStyle(color: Colors.white54)
                          )
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchLibrary,
                          child: GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3, 
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.6,
                            ),
                            itemCount: _myLibrary.length,
                            itemBuilder: (context, index) {
                              final item = _myLibrary[index];
                              
                              return Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E1E),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Gambar Game
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                        child: Image.network(
                                          item["image_url"] ?? "", 
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            color: Colors.grey[800], 
                                            child: const Icon(Icons.broken_image, color: Colors.white54)
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Judul & Tombol Hapus
                                    Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: Column(
                                        children: [
                                          Text(
                                            item["game_title"] ?? "Unknown",
                                            style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 4),
                                          // Tombol Sampah (Refund) dengan Konfirmasi
                                          InkWell(
                                            onTap: () => _confirmRefund(item['id'], item['game_title']),
                                            child: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}