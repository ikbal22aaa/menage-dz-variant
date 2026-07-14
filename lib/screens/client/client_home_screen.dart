import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart' as app;
import '../../providers/team_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/team_card.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/loading_widget.dart';
import '../client/client_book_screen.dart';
import '../client/client_team_detail_screen.dart';
import '../client/client_bookings_screen.dart';
import '../client/client_profile_screen.dart';
import '../common/settings_screen.dart';
import '../client/favorites_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _currentTab = 0;
  String _selectedCity = 'Alger';
  String _selectedService = '';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeamProvider>().loadTeams();
      context.read<BookingProvider>().loadBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: [
          _buildHomeTab(),
          _buildBookingsTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Reservations'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF2E7D32),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MenageDz',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une equipe...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        value: _selectedCity,
                        dropdownColor: Colors.white,
                        underline: const SizedBox(),
                        isExpanded: true,
                        items: AppConstants.wilayas.take(20).map((w) {
                          return DropdownMenuItem(
                            value: w['name'] as String,
                            child: Text(w['name'] as String, style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedCity = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Tous', ''),
                      const SizedBox(width: 8),
                      ...AppConstants.serviceTypes.entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildFilterChip(
                            e.value['name'] as String,
                            e.key,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<TeamProvider>(
              builder: (context, teamProvider, _) {
                if (teamProvider.isLoading) {
                  return const LoadingWidget(message: 'Chargement des equipes...');
                }

                var teams = teamProvider.teams;

                if (_selectedCity.isNotEmpty) {
                  teams = teams.where((t) => t.city == _selectedCity).toList();
                }

                if (_selectedService.isNotEmpty) {
                  teams = teams.where((t) => t.services.contains(_selectedService)).toList();
                }

                if (_searchQuery.isNotEmpty) {
                  teams = teams.where((t) =>
                    t.name.toLowerCase().contains(_searchQuery.toLowerCase())
                  ).toList();
                }

                if (teams.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.cleaning_services,
                    title: 'Aucune equipe disponible',
                    subtitle: 'Aucune equipe trouvee dans cette ville',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => teamProvider.loadTeams(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: teams.length,
                    itemBuilder: (context, index) {
                      return TeamCard(
                        team: teams[index],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClientTeamDetailScreen(
                                teamId: teams[index].id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedService == value;
    return FilterChip(
      label: Text(label, style: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF2E7D32),
        fontSize: 12,
      )),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedService = value),
      selectedColor: const Color(0xFF2E7D32),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF2E7D32)),
      ),
    );
  }

  Widget _buildBookingsTab() {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Mes Reservations',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Consumer<BookingProvider>(
              builder: (context, bookingProvider, _) {
                if (bookingProvider.isLoading) {
                  return const LoadingWidget();
                }

                final bookings = bookingProvider.bookings;

                if (bookings.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.calendar_today,
                    title: 'Aucune reservation',
                    subtitle: 'Commencez par reserver un service',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => bookingProvider.loadBookings(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      return BookingCard(
                        booking: bookings[index],
                        onTap: () => _showBookingDetail(bookings[index]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SafeArea(
      child: Consumer<app.AuthProvider>(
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
                const SizedBox(height: 16),
                Text(
                  user?.name ?? 'Utilisateur',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.city ?? '',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),
                _buildProfileOption(Icons.edit, 'Modifier le profil', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientProfileScreen()));
                }),
                _buildProfileOption(Icons.calendar_today, 'Mes Reservations', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientBookingsScreen()));
                }),
                _buildProfileOption(Icons.star, 'Mes Avis', () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Consultez vos avis dans la page d\'equipe'),
                      backgroundColor: Color(0xFF2E7D32),
                    ),
                  );
                }),
                _buildProfileOption(Icons.favorite, 'Mes Equipes', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()));
                }),
                _buildProfileOption(Icons.settings, 'Parametres', () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                }),
                const SizedBox(height: 16),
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

  Widget _buildProfileOption(IconData icon, String title, VoidCallback? onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: onTap,
    );
  }

  void _showBookingDetail(dynamic booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.3,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Reservation #${booking.id.substring(0, 8)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Service', booking.serviceTypeLabel),
                  _buildDetailRow('Surface', '${booking.surface} m2'),
                  _buildDetailRow('Date', '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
                  _buildDetailRow('Heure', booking.timeSlot),
                  _buildDetailRow('Adresse', booking.address),
                  _buildDetailRow('Prix', '${booking.price.toStringAsFixed(0)} DA'),
                  _buildDetailRow('Statut', booking.statusLabel),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
