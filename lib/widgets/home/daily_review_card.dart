import 'package:flutter/material.dart';
import '../../utils/review_calculator.dart';
import '../../utils/constants.dart';

class DailyReviewCard extends StatelessWidget {
  final DailyReview review;
  final bool isToday;

  const DailyReviewCard({
    super.key,
    required this.review,
    this.isToday = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = ReviewCalculator.getReviewColor(review.level);
    final emoji = ReviewCalculator.getReviewEmoji(review.level);

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.transparent, Colors.transparent]
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.transparent,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 0,
              children: [
                // Sticker Image
                Container(
                  width: 120,
                  height: 230,
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Image.asset(
                      review.stickerPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to emoji if image not found
                        return Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 64),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Message and Stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Message
                      Text(
                        review.message,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      
                    ],
                  ),
                ),
              ],
            ),
           
          ],
        ),
      ),
    );
  }
}