import 'package:flutter/material.dart';
import 'AccountInfoPage.dart'; // IMPORT INI
import 'NotificationsPage.dart'; // IMPORT INI

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _nav(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (c) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2838),
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF171A21),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          _buildSectionHeader("General"),
          
          // ARAHKAN KE ACCOUNT INFO
          _buildSettingsItem(context, Icons.person, "Account Information", "Manage details & password", 
             () => _nav(context, const AccountInfoPage())),
             
          // ARAHKAN KE NOTIFICATIONS
          _buildSettingsItem(context, Icons.notifications, "Notifications", "On", 
             () => _nav(context, const NotificationsPage())),
             
          _buildSettingsItem(context, Icons.language, "Language", "English", () {}),
          
          const SizedBox(height: 20),
          _buildSectionHeader("About"),
          _buildSettingsItem(context, Icons.info, "App Version", "1.0.0", () {}),
          _buildSettingsItem(context, Icons.description, "Terms of Service", "", () {}),
          _buildSettingsItem(context, Icons.privacy_tip, "Privacy Policy", "", () {}),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(title.toUpperCase(), style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildSettingsItem(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 12)) : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
      onTap: onTap,
    );
  }
}