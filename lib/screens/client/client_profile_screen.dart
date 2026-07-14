import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as app;
import '../client/client_bookings_screen.dart';
import '../common/settings_screen.dart';

class ClientProfileScreen extends StatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    final user = context.read<app.AuthProvider>().userModel;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _selectedCity = user?.city;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() => _isEditing = !_isEditing);
              if (!_isEditing) {
                final user = context.read<app.AuthProvider>().userModel;
                _nameController.text = user?.name ?? '';
                _emailController.text = user?.email ?? '';
                _phoneController.text = user?.phone ?? '';
                _selectedCity = user?.city;
              }
            },
          ),
        ],
      ),
      body: Consumer<app.AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.userModel;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                  backgroundImage: user?.photoUrl != null
                      ? NetworkImage(user!.photoUrl!)
                      : null,
                  child: user?.photoUrl == null
                      ? const Icon(Icons.person, size: 50, color: Color(0xFF2E7D32))
                      : null,
                ),
                const SizedBox(height: 24),
                _buildTextField('Nom complet', _nameController, Icons.person),
                const SizedBox(height: 16),
                _buildTextField('Email', _emailController, Icons.email),
                const SizedBox(height: 16),
                _buildTextField('Telephone', _phoneController, Icons.phone),
                const SizedBox(height: 16),

                if (_isEditing) ...[
                  DropdownButtonFormField<String>(
                    value: _selectedCity,
                    decoration: InputDecoration(
                      labelText: 'Ville',
                      prefixIcon: const Icon(Icons.location_city),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Alger', child: Text('Alger')),
                      DropdownMenuItem(value: 'Oran', child: Text('Oran')),
                      DropdownMenuItem(value: 'Constantine', child: Text('Constantine')),
                      DropdownMenuItem(value: 'Annaba', child: Text('Annaba')),
                      DropdownMenuItem(value: 'Blida', child: Text('Blida')),
                    ],
                    onChanged: (value) => setState(() => _selectedCity = value),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        await auth.updateUserData({
                          'name': _nameController.text.trim(),
                          'email': _emailController.text.trim(),
                          'city': _selectedCity,
                        });
                        setState(() => _isEditing = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profil mis a jour'),
                              backgroundColor: Color(0xFF2E7D32),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Sauvegarder'),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 24),
                  _buildQuickLink(Icons.calendar_today, 'Mes Reservations', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientBookingsScreen()));
                  }),
                  _buildQuickLink(Icons.star, 'Mes Avis', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Consultez vos avis dans la page d\'equipe'),
                        backgroundColor: Color(0xFF2E7D32),
                      ),
                    );
                  }),
                  _buildQuickLink(Icons.settings, 'Parametres', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                  }),
                ],

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Deconnexion'),
                          content: const Text('Voulez-vous vraiment vous deconnecter?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Annuler'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Deconnexion', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await auth.signOut();
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text('Se deconnecter', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      enabled: _isEditing,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildQuickLink(IconData icon, String title, VoidCallback? onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: onTap,
    );
  }
}
