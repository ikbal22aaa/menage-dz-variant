import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/review_model.dart';
import '../../providers/review_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/review_tile.dart';

class ReviewsScreen extends StatefulWidget {
  final String teamId;
  final String teamName;

  const ReviewsScreen({super.key, required this.teamId, required this.teamName});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().loadReviewsForTeam(widget.teamId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Avis - ${widget.teamName}'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<ReviewProvider>(
        builder: (context, reviewProvider, _) {
          if (reviewProvider.isLoading) {
            return const LoadingWidget();
          }

          final reviews = reviewProvider.reviews;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Color(0xFF2E7D32),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 40),
                    const SizedBox(width: 12),
                    Text(
                      reviewProvider.averageRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${reviews.length} avis)',
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: reviews.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.reviews,
                        title: 'Aucun avis',
                        subtitle: 'Soyez le premier a donner votre avis',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: reviews.length,
                        itemBuilder: (context, index) {
                          return ReviewTile(review: reviews[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
