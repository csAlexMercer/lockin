import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'LockedIn';
  static const String appIconPath = 'assets/logo.png';
  static const List<int> slabDurations = [
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
  ];
  static const int minProductivityScore = -5;
  static const int maxProductivityScore = 5;
  static const int defaultSlabDuration = 30; // 30 minutes
  static const int defaultWakingStart = 360; // 6:00 AM
  static const int defaultWakingEnd = 1320; // 10:00 PM

  static const String notifEverySlab = 'every_slab';
  static const String notifHourly = 'hourly';
  static const String notifEvery2Hours = 'every_2_hours';
  static const String notifEndOfDay = 'end_of_day';
  static const String notifNone = 'none';
  static const String defaultNotificationFrequency = notifHourly;
}

class AppColors {
  static const Color negativeExtreme = Color(0xFFD32F2F); // Red -5
  static const Color negative = Color(0xFFE57373);
  static const Color neutral = Color(0xFFFAEB3B); // Yellow 0
  static const Color positive = Color(0xFF81C784);
  static const Color positiveExtreme = Color(0xFF388E3C);

  static const Color primaryColor = Color.fromARGB(255, 0, 0, 0);
  static const Color accentColor = Color(0xFF00BCD4);
  static const Color backgroundColor = Color.fromARGB(255, 255, 255, 255);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color.fromARGB(255, 255, 255, 255);
  static const Color textSecondary = Color.fromARGB(255, 176, 176, 176);
}
