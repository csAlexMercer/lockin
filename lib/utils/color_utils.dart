import 'package:flutter/material.dart';
import 'constants.dart';

class ColorUtils {
  // Get color based on productivity score (-5 to 5)
  static Color getProductivityColor(int score) {
    // Clamp score to valid range
    score = score.clamp(-5, 5);
    
    if (score < 0) {
      // Interpolate between red (-5) and yellow (0)
      final t = (score + 5) / 5.0; // 0.0 to 1.0
      return Color.lerp(AppColors.negativeExtreme, AppColors.neutral, t)!;
    } else if (score > 0) {
      // Interpolate between yellow (0) and green (5)
      final t = score / 5.0; // 0.0 to 1.0
      return Color.lerp(AppColors.neutral, AppColors.positiveExtreme, t)!;
    } else {
      return AppColors.neutral; // score == 0
    }
  }

  // Get lighter version of color for backgrounds
  static Color getLighterColor(Color color, [double amount = 0.3]) {
    return Color.lerp(color, Colors.white, amount)!;
  }
}