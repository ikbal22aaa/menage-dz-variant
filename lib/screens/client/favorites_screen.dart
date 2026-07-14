import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/favorite_model.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/auth_provider.dart' as app;
import '../../widgets/loading_widget.dart';
import '../client/client_team_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<app.AuthProvider>();
      if (auth.uid != null) {
        context.read<FavoriteProvider>().loadFavorites(auth.uid!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Equipes Preferees'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, _) {
          if (favoriteProvider.isLoading) {
            return const LoadingWidget();
          }

          final favorites = favoriteProvider.favorites;

          if (favorites.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.favorite_border,
              title: 'Aucune equipe preferee',
              subtitle: 'Ajoutez des equipes a vos favoris pour les retrouver ici',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              return _buildFavoriteCard(favorites[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildFavoriteCard(FavoriteModel favorite) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClientTeamDetailScreen(teamId: favorite.teamId),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                backgroundImage: favorite.teamPhotoUrl != null
                    ? NetworkImage(favorite.teamPhotoUrl!)
                    : null,
                child: favorite.teamPhotoUrl == null
                    ? const Icon(Icons.cleaning_services, color: Color(0xFF2E7D32))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      favorite.teamName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_city, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(favorite.teamCity, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(favorite.teamRating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () async {
                  final auth = context.read<app.AuthProvider>();
                  if (auth.uid != null) {
                    await context.read<FavoriteProvider>().toggleFavorite(
                      clientId: auth.uid!,
                      teamId: favorite.teamId,
                      teamName: favorite.teamName,
                      teamPhotoUrl: favorite.teamPhotoUrl,
                      teamCity: favorite.teamCity,
                      teamRating: favorite.teamRating,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
