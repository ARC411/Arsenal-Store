class ApiConfig {
  // Ganti IP di sini saja, otomatis semua halaman berubah!
  // Pakai 10.0.2.2 untuk Emulator
  // Pakai 192.168.x.x untuk HP Fisik (Cek ipconfig di CMD)
  static const String baseUrl = "http://10.0.2.2/arsenal_api"; 
  
  // Endpoint list (Biar gak typo pas ngetik url)
  static const String getGames = "$baseUrl/get_games.php";
  static const String searchGames = "$baseUrl/search_games.php";
  static const String getUser = "$baseUrl/get_user.php";
  static const String updateProfile = "$baseUrl/update_profile.php";
  static const String getLibrary = "$baseUrl/get_library.php";
  static const String addToCart = "$baseUrl/add_to_cart.php";
  static const String deleteCart = "$baseUrl/delete_cart.php";
}