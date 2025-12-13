import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'GameDetailPage.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List _foundGames = [];
  bool _isLoading = false;

  Future<void> _runFilter(String keyword) async {
    if (keyword.isEmpty) {
      setState(() => _foundGames = []);
      return;
    }
    setState(() => _isLoading = true);
    
    // Gunakan IP yang sesuai (10.0.2.2 untuk Emulator)
    final url = Uri.parse('http://10.0.2.2/arsenal_api/search_games.php?keyword=$keyword');
    
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _foundGames = jsonDecode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: ()=> Navigator.pop(context)),
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search games...', hintStyle: TextStyle(color: Colors.white54), border: InputBorder.none
          ),
          onChanged: _runFilter,
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ListView.builder(
            itemCount: _foundGames.length,
            itemBuilder: (context, index) {
              final game = _foundGames[index];
              return ListTile(
                leading: Image.network(
                  game['image_url'], 
                  width: 50, 
                  fit: BoxFit.cover, 
                  errorBuilder: (_,__,___)=>const Icon(Icons.error)
                ),
                title: Text(game['title'], style: const TextStyle(color: Colors.white)),
                subtitle: Text(game['price'], style: const TextStyle(color: Colors.greenAccent)),
                onTap: () {
                   // 1. Ambil data Features
                   String featureString = game['features'] ?? "Standard";
                   
                   // 2. Ambil Data Baru (Description, Platform, Specs)
                   // Gunakan '??' untuk memberi nilai default jika di database kosong
                   String descString = game['description'] ?? "No description available.";
                   String platformString = game['platforms'] ?? "PC, Console";
                   String reqString = game['requirements'] ?? "Standard System Requirements.";

                   // 3. Kirim SEMUA data ke GameDetailPage
                   Navigator.push(context, MaterialPageRoute(builder: (c) => GameDetailPage(
                     title: game['title'], 
                     imageUrl: game['image_url'], 
                     price: game['price'], 
                     features: featureString.split(','),
                     
                     // INI BAGIAN YANG TADI ERROR (Sekarang sudah ditambah):
                     description: descString,
                     platforms: platformString,
                     requirements: reqString,
                   )));
                },
              );
            },
          ),
    );
  }
}