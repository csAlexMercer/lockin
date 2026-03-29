import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'dart:async';
import 'database_provider.dart';
import '../models/slab_review.dart';
import '../models/user_settings.dart';
import 'user_settings_provider.dart';

class GrowthData {
  final List<DayGrowth> last7Days;
  final List<WeekGrowth> last30Days;

  GrowthData({required this.last7Days, required this.last30Days});
}

class DayGrowth {
  final DateTime date;
  final Map<int, double> hourlyScores; // hour (0-23) -> average score
  final double totalScore;
  final int totalSlabs;

  DayGrowth({
    required this.date,
    required this.hourlyScores,
    required this.totalScore,
    required this.totalSlabs,
  });
}

class WeekGrowth {
  final DateTime weekStartDate;
  final Map<int, double> dailyScores; // day (0-6) -> average score
  final double totalScore;
  final int totalSlabs;

  WeekGrowth({
    required this.weekStartDate,
    required this.dailyScores,
    required this.totalScore,
    required this.totalSlabs,
  });
}

class GrowthNotifier extends StateNotifier<AsyncValue<GrowthData>> {
  final Isar isar;
  final UserSettings settings;
  final Completer<void> _initializedCompleter = Completer<void>();

  Future<void> get initialized => _initializedCompleter.future;

  GrowthNotifier(this.isar, this.settings) : super(const AsyncValue.loading()) {
    _loadGrowthData();
  }

  Future<void> _loadGrowthData() async {
    state = const AsyncValue.loading();
    try {
      final last7Days = await _calculateLast7Days();
      final last30Days = await _calculateLast30Days();

      state = AsyncValue.data(
        GrowthData(last7Days: last7Days, last30Days: last30Days),
      );

      if (!_initializedCompleter.isCompleted) {
        _initializedCompleter.complete();
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);

      if (!_initializedCompleter.isCompleted) {
        _initializedCompleter.complete();
      }
    }
  }

  Future<void> refresh() async {
    await _loadGrowthData();
  }

  Future<List<DayGrowth>> _calculateLast7Days() async {
    final today = DateTime.now();
    final days = <DayGrowth>[];

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final startOfDay = DateTime(date.year, date.month, date.day);

      final slabs = await isar.slabReviews
          .filter()
          .dateDayEqualTo(startOfDay)
          .findAll();

      // Calculate hourly scores
      final hourlyScores = <int, List<int>>{};

      for (var slab in slabs) {
        final hour = slab.slabStartTime.hour;
        if (!hourlyScores.containsKey(hour)) {
          hourlyScores[hour] = [];
        }
        hourlyScores[hour]!.add(slab.productivityScore);
      }

      // Average scores for each hour
      final hourlyAverages = <int, double>{};
      hourlyScores.forEach((hour, scores) {
        hourlyAverages[hour] = scores.reduce((a, b) => a + b) / scores.length;
      });

      // Calculate total score for the day
      final totalScore = slabs.isEmpty
          ? 0.0
          : slabs
                .map((s) => s.productivityScore)
                .reduce((a, b) => a + b)
                .toDouble();

      days.add(
        DayGrowth(
          date: startOfDay,
          hourlyScores: hourlyAverages,
          totalScore: totalScore,
          totalSlabs: slabs.length,
        ),
      );
    }

    return days;
  }

  Future<List<WeekGrowth>> _calculateLast30Days() async {
    final today = DateTime.now();
    final weeks = <WeekGrowth>[];

    // Calculate 4-5 weeks of data
    for (int weekIndex = 4; weekIndex >= 0; weekIndex--) {
      final weekStart = today.subtract(
        Duration(days: (weekIndex * 7) + today.weekday - 1),
      );
      final weekStartDay = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day,
      );

      final dailyScores = <int, List<int>>{};
      int totalSlabsInWeek = 0;

      // Get data for each day of the week
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final date = weekStartDay.add(Duration(days: dayOffset));

        // Only include days up to today
        if (date.isAfter(today)) break;

        final startOfDay = DateTime(date.year, date.month, date.day);

        final slabs = await isar.slabReviews
            .filter()
            .dateDayEqualTo(startOfDay)
            .findAll();

        if (slabs.isNotEmpty) {
          dailyScores[dayOffset] = slabs
              .map((s) => s.productivityScore)
              .toList();
          totalSlabsInWeek += slabs.length;
        }
      }

      // Calculate average score for each day
      final dailyAverages = <int, double>{};
      dailyScores.forEach((day, scores) {
        dailyAverages[day] = scores.reduce((a, b) => a + b) / scores.length;
      });

      // Calculate total score for the week
      double totalWeekScore = 0.0;
      dailyScores.values.forEach((scores) {
        totalWeekScore += scores.reduce((a, b) => a + b).toDouble();
      });

      weeks.add(
        WeekGrowth(
          weekStartDate: weekStartDay,
          dailyScores: dailyAverages,
          totalScore: totalWeekScore,
          totalSlabs: totalSlabsInWeek,
        ),
      );
    }

    return weeks.reversed.toList(); // Most recent week last
  }

  // Get waking hours range for grid display
  List<int> getWakingHours() {
    final startHour = settings.wakingStartMinutes ~/ 60;
    final endHour = settings.wakingEndMinutes ~/ 60;

    final hours = <int>[];
    if (endHour > startHour) {
      for (int hour = startHour; hour <= endHour; hour++) {
        hours.add(hour);
      }
    } else {
      // Handle overnight
      for (int hour = startHour; hour < 24; hour++) {
        hours.add(hour);
      }
      for (int hour = 0; hour <= endHour; hour++) {
        hours.add(hour);
      }
    }

    return hours;
  }
}

final growthProvider =
    StateNotifierProvider<GrowthNotifier, AsyncValue<GrowthData>>((ref) {
      final isar = ref
          .watch(isarProvider)
          .maybeWhen(data: (isar) => isar, orElse: () => null);
      final settings = ref.watch(userSettingsProvider);

      if (isar == null || settings == null) {
        throw StateError('growthProvider accessed before settings are ready');
      }

      return GrowthNotifier(isar, settings);
    });

final growthInitializationProvider = FutureProvider<void>((ref) async {
  await ref.watch(userSettingsInitializationProvider.future);

  final settings = ref.watch(userSettingsProvider);
  if (settings == null) {
    return;
  }

  final notifier = ref.watch(growthProvider.notifier);
  await notifier.initialized;
});
