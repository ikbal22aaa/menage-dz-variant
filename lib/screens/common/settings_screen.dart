import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  String _selectedLanguage = 'Francais';
  String _selectedCurrency = 'DA';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _emailNotifications = prefs.getBool('email_notifications') ?? true;
      _smsNotifications = prefs.getBool('sms_notifications') ?? false;
      _selectedLanguage = prefs.getString('language') ?? 'Francais';
      _selectedCurrency = prefs.getString('currency') ?? 'DA';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parametres'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Notifications'),
            _buildSwitchTile(
              Icons.notifications,
              'Notifications push',
              'Recevoir les notifications sur votre appareil',
              _notificationsEnabled,
              (value) {
                setState(() => _notificationsEnabled = value);
                _saveSetting('notifications_enabled', value);
              },
            ),
            _buildSwitchTile(
              Icons.email,
              'Notifications email',
              'Recevoir les notifications par email',
              _emailNotifications,
              (value) {
                setState(() => _emailNotifications = value);
                _saveSetting('email_notifications', value);
              },
            ),
            _buildSwitchTile(
              Icons.sms,
              'Notifications SMS',
              'Recevoir les notifications par SMS',
              _smsNotifications,
              (value) {
                setState(() => _smsNotifications = value);
                _saveSetting('sms_notifications', value);
              },
            ),
            const Divider(height: 1),
            _buildSectionHeader('Preference'),
            _buildDropdownTile(
              Icons.language,
              'Langue',
              'Choisir la langue de l\'application',
              _selectedLanguage,
              ['Francais', 'Arabe', 'Anglais'],
              (value) {
                setState(() => _selectedLanguage = value!);
                _saveSetting('language', value);
              },
            ),
            _buildDropdownTile(
              Icons.attach_money,
              'Devise',
              'Devise pour l\'affichage des prix',
              _selectedCurrency,
              ['DA', 'EUR', 'USD'],
              (value) {
                setState(() => _selectedCurrency = value!);
                _saveSetting('currency', value);
              },
            ),
            const Divider(height: 1),
            _buildSectionHeader('A propos'),
            _buildInfoTile(
              Icons.info_outline,
              'Version',
              'v${AppConstants.appVersion}',
            ),
            _buildInfoTile(
              Icons.cleaning_services,
              'Application',
              AppConstants.appName,
            ),
            _buildActionTile(
              Icons.description,
              'Conditions d\'utilisation',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bientot disponible'),
                    backgroundColor: Color(0xFF2E7D32),
                  ),
                );
              },
            ),
            _buildActionTile(
              Icons.privacy_tip,
              'Politique de confidentialite',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bientot disponible'),
                    backgroundColor: Color(0xFF2E7D32),
                  ),
                );
              },
            ),
            _buildActionTile(
              Icons.contact_support,
              'Nous contacter',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Email: contact@menagedz.dz'),
                    backgroundColor: Color(0xFF2E7D32),
                  ),
                );
              },
            ),
            _buildActionTile(
              Icons.star_rate,
              'Noter l\'application',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Merci de nous noter!'),
                    backgroundColor: Color(0xFF2E7D32),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2E7D32),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      secondary: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF2E7D32),
    );
  }

  Widget _buildDropdownTile(
    IconData icon,
    String title,
    String subtitle,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: Text(value, style: TextStyle(color: Colors.grey[600])),
    );
  }

  Widget _buildActionTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
