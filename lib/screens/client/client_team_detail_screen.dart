import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/team_model.dart';
import '../../providers/team_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/auth_provider.dart' as app;
import '../../widgets/loading_widget.dart';
import '../../widgets/rating_bar.dart';
import '../../widgets/review_tile.dart';
import '../client/client_book_screen.dart';
import '../common/reviews_screen.dart';

class ClientTeamDetailScreen extends StatefulWidget {
  final String teamId;

  const ClientTeamDetailScreen({super.key, required this.teamId});

  @override
  State<ClientTeamDetailScreen> createState() => _ClientTeamDetailScreenState();
}

class _ClientTeamDetailScreenState extends State<ClientTeamDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TeamProvider>().loadTeams();
      context.read<ReviewProvider>().loadReviewsForTeam(widget.teamId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TeamProvider>(
        builder: (context, teamProvider, _) {
          final team = teamProvider.teams.where((t) => t.id == widget.teamId).firstOrNull;

          if (team == null) {
            return const LoadingWidget(message: 'Chargement...');
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                actions: [
                  Consumer2<FavoriteProvider, app.AuthProvider>(
                    builder: (context, favoriteProvider, auth, _) {
                      final isFav = favoriteProvider.isFavorite(widget.teamId);
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.white,
                        ),
                        onPressed: () async {
                          if (auth.uid == null) return;
                          await favoriteProvider.toggleFavorite(
                            clientId: auth.uid!,
                            teamId: widget.teamId,
                            teamName: team.name,
                            teamPhotoUrl: team.photoUrl,
                            teamCity: team.city,
                            teamRating: team.rating,
                          );
                        },
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    team.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
                    ),
                  ),
                  background: team.photoUrl != null
                      ? Image.network(team.photoUrl!, fit: BoxFit.cover)
                      : Container(
                          color: const Color(0xFF2E7D32),
                          child: const Icon(
                            Icons.cleaning_services,
                            size: 80,
                            color: Colors.white54,
                          ),
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_city, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 8),
                          Text('${team.city}, ${team.district}'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      RatingBarDisplay(rating: team.rating),
                      Text('(${team.totalReviews} avis)'),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: team.services.map((service) {
                          return Chip(
                            label: Text(service, style: const TextStyle(fontSize: 12)),
                            backgroundColor: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                          );
                        }).toList(),
                      ),
                      if (team.description != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          team.description!,
                          style: TextStyle(color: Colors.grey[700], height: 1.5),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientBookScreen(team: team),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reserver',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Avis clients',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReviewsScreen(
                                    teamId: widget.teamId,
                                    teamName: team.name,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Voir tous'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Consumer<ReviewProvider>(
                builder: (context, reviewProvider, _) {
                  final reviews = reviewProvider.reviews.take(3).toList();

                  if (reviews.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Aucun avis pour le moment'),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ReviewTile(review: reviews[index]);
                      },
                      childCount: reviews.length,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
