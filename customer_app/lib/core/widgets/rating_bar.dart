import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

class AppRatingBar extends StatelessWidget {
  final double rating;
  final int ratingCount;
  final bool showCount;
  final double starSize;
  final double fontSize;

  const AppRatingBar({
    super.key,
    required this.rating,
    this.ratingCount = 0,
    this.showCount = true,
    this.starSize = 16,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, size: 16, color: AppColors.accent),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        if (showCount && ratingCount > 0) ...[
          const SizedBox(width: 4),
          Text(
            '($ratingCount)',
            style: TextStyle(
              fontFamily: 'Noto Sans Arabic',
              fontSize: fontSize - 2,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
