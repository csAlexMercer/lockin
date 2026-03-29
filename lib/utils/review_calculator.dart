import 'package:flutter/material.dart';

import '../models/slab_review.dart';

class DailyReview {
  final double averageScore;
  final String message;
  final String stickerPath;
  final ReviewLevel level;
  final int totalPassedSlabs;
  final int loggedSlabs;
  final int unloggedPastSlabs;
  final int futureSlabs;

  DailyReview({
    required this.averageScore,
    required this.message,
    required this.stickerPath,
    required this.level,
    required this.totalPassedSlabs,
    required this.loggedSlabs,
    required this.unloggedPastSlabs,
    required this.futureSlabs,
  });
}

enum ReviewLevel {
  terrible, // -5
  poor, // -4 to -1
  neutral, // 0
  good, // 1 to 3
  excellent, // 4 to 5
}

class ReviewCalculator {
  /// Calculate daily review based on logged slabs and total slabs for the day
  static DailyReview calculateDailyReview({
    required List<SlabReview> loggedSlabs,
    required int totalSlabsInDay,
    required int currentSlabNumber,
  }) {
    final loggedCount = loggedSlabs.length;
    final passedSlabs = currentSlabNumber;
    final unloggedPastSlabs = passedSlabs - loggedCount;
    final futureSlabs = totalSlabsInDay - passedSlabs;

    // Calculate average with unlogged slabs counting as -2
    double average;
    if (totalSlabsInDay == 0) {
      average = 0;
    } else {
      final loggedSum = loggedSlabs.fold<int>(
        0,
        (sum, slab) => sum + slab.productivityScore,
      );
      final unloggedPenalty = unloggedPastSlabs * -2;
      final totalScore = loggedSum + unloggedPenalty;
      average = totalScore / passedSlabs;
    }

    // Determine review level
    final level = _getReviewLevel(average);

    return DailyReview(
      averageScore: average,
      message: _getMessage(level, loggedCount, unloggedPastSlabs, futureSlabs),
      stickerPath: _getStickerPath(level),
      level: level,
      totalPassedSlabs: passedSlabs,
      loggedSlabs: loggedCount,
      unloggedPastSlabs: unloggedPastSlabs,
      futureSlabs: futureSlabs,
    );
  }

  static ReviewLevel _getReviewLevel(double average) {
    if (average <= -5) {
      return ReviewLevel.terrible;
    } else if (average >= -4 && average <= -1) {
      return ReviewLevel.poor;
    } else if (average > -1 && average < 1) {
      return ReviewLevel.neutral;
    } else if (average >= 1 && average <= 3) {
      return ReviewLevel.good;
    } else {
      return ReviewLevel.excellent;
    }
  }

  static String _getStickerPath(ReviewLevel level) {
    switch (level) {
      case ReviewLevel.terrible:
        return 'assets/stickers/sticker1.png';
      case ReviewLevel.poor:
        return 'assets/stickers/sticker2.png';
      case ReviewLevel.neutral:
        return 'assets/stickers/sticker3.png';
      case ReviewLevel.good:
        return 'assets/stickers/sticker4.png';
      case ReviewLevel.excellent:
        return 'assets/stickers/sticker5.png';
    }
  }

  static String _getMessage(ReviewLevel level, int logged, int unloggedPastSlabs, int futureSlabs) {
    switch (level) {
      case ReviewLevel.terrible:
        if (unloggedPastSlabs > logged) {
          return "Today was tough, and many slabs went unlogged. You are better than this!";
        }
        return "Today was challenging. Remember, this is not the real you!";

      case ReviewLevel.poor:
        if (unloggedPastSlabs > 5) {
          return "You missed several check-ins today. Try keeping the notifications on and logging more slabs.";
        }
        return "Today was not the best day. Remember, you need to be consistent to see progress!";

      case ReviewLevel.neutral:
        if (unloggedPastSlabs > 4) {
          return "A balanced day! Logging more slabs will give you better insights!";
        }
        return "A steady day of productivity. But you can push for more, I know you can!";

      case ReviewLevel.good:
        if (logged == logged + unloggedPastSlabs) {
          return "Great job! You logged everything and stayed productive! Keep it up!";
        }
        return "Solid work today! You're making good progress I am proud of you!";

      case ReviewLevel.excellent:
        if (logged == logged + unloggedPastSlabs) {
          return "WOAH!!!! Slow down champ. You were the most productive person here today!";
        }
        return "Fantastic day! You're crushing it! You are among the most productive people here today!";
    }
  }

  /// Get color for the review level
  static Color getReviewColor(ReviewLevel level) {
    switch (level) {
      case ReviewLevel.terrible:
        return const Color(0xFFD32F2F); // Red
      case ReviewLevel.poor:
        return const Color(0xFFFF6F00); // Orange
      case ReviewLevel.neutral:
        return const Color(0xFFFDD835); // Yellow
      case ReviewLevel.good:
        return const Color(0xFF66BB6A); // Light Green
      case ReviewLevel.excellent:
        return const Color(0xFF2E7D32); // Dark Green
    }
  }

  /// Get emoji for the review level
  static String getReviewEmoji(ReviewLevel level) {
    switch (level) {
      case ReviewLevel.terrible:
        return '😞';
      case ReviewLevel.poor:
        return '😕';
      case ReviewLevel.neutral:
        return '😐';
      case ReviewLevel.good:
        return '😊';
      case ReviewLevel.excellent:
        return '🤩';
    }
  }
}
