import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../config/theme.dart';

class RatingBarDisplay extends StatelessWidget {
  final double rating;
  final double size;
  final int itemCount;

  const RatingBarDisplay({
    super.key,
    required this.rating,
    this.size = 20,
    this.itemCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBarIndicator(
      rating: rating,
      itemBuilder: (context, index) => const Icon(
        Icons.star,
        color: Color(0xFFFFB300),
      ),
      itemCount: itemCount,
      itemSize: size,
      direction: Axis.horizontal,
    );
  }
}

class RatingBarInput extends StatelessWidget {
  final double initialRating;
  final ValueChanged<double> onRatingUpdate;
  final double itemSize;

  const RatingBarInput({
    super.key,
    this.initialRating = 0,
    required this.onRatingUpdate,
    this.itemSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: initialRating,
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: false,
      itemCount: 5,
      itemSize: itemSize,
      itemPadding: const EdgeInsets.symmetric(horizontal: 2),
      itemBuilder: (context, index) => const Icon(
        Icons.star,
        color: Color(0xFFFFB300),
      ),
      onRatingUpdate: onRatingUpdate,
      glowColor: const Color(0xFFFFB300).withOpacity(0.3),
    );
  }
}

class RatingBarWithLabel extends StatelessWidget {
  final double rating;
  final int totalReviews;

  const RatingBarWithLabel({
    super.key,
    required this.rating,
    this.totalReviews = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RatingBarIndicator(
          rating: rating,
          itemBuilder: (context, index) => const Icon(
            Icons.star,
            color: Color(0xFFFFB300),
          ),
          itemCount: 5,
          itemSize: 16,
          direction: Axis.horizontal,
        ),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        if (totalReviews > 0) ...[
          const SizedBox(width: 4),
          Text(
            '($totalReviews avis)',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
