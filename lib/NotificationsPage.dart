import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _pushNotif = true;
  bool _emailNotif = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Load status dari memori
  Future<void> _loadSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotif = prefs.getBool('push_notif') ?? true;
      _emailNotif = prefs.getBool('email_notif') ?? false;
    });
  }

  // Simpan perubahan ke memori
  Future<void> _updateSetting(String key, bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'push_notif') _pushNotif = value;
      if (key == 'email_notif') _emailNotif = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2838),
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF171A21),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildToggle("Push Notifications", "Receive promo & updates", _pushNotif, (val) => _updateSetting('push_notif', val)),
            const Divider(color: Colors.white10),
            _buildToggle("Email Newsletters", "Receive weekly digest", _emailNotif, (val) => _updateSetting('email_notif', val)),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.greenAccent,
      tileColor: const Color(0xFF2A475E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}