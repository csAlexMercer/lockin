import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'database_provider.dart';
import '../models/slab_review.dart';
import '../models/user_settings.dart';
import 'user_settings_provider.dart';
import '../utils/time_utils.dart';

final slabProvider =
    StateNotifierProvider.family<SlabNotifier, List<SlabReview>, UserSettings>((
      ref,
      settings,
    ) {
      final isar = ref
          .watch(isarProvider)
          .maybeWhen(data: (isar) => isar, orElse: () => null);

      if (isar == null) {
        throw StateError('slabProvider accessed before Isar is ready');
      }

      return SlabNotifier(isar, settings);
    });

class SlabNotifier extends StateNotifier<List<SlabReview>> {
  final Isar isar;
  final UserSettings userSettings;
  final Completer<void> _initializedCompleter = Completer<void>();

  Future<void> get initialized => _initializedCompleter.future;

  SlabNotifier(this.isar, this.userSettings) : super([]) {
    _loadTodaysSlabs();
  }

  Future<void> _loadTodaysSlabs() async {
    final now = DateTime.now();

    // Get the waking day start (NOT midnight!)
    final wakingDayStart = TimeUtils.getWakingDayStart(
      now,
      userSettings.wakingStartMinutes,
    );

    // Get the waking day range
    final range = TimeUtils.getWakingDayRange(
      wakingDayStart,
      userSettings.wakingStartMinutes,
      userSettings.wakingEndMinutes,
    );

    // Query slabs within this waking period
    try {
      final slabs = await isar.slabReviews
          .where()
          .filter()
          .slabStartTimeGreaterThan(range['start']!, include: true)
          .and()
          .slabStartTimeLessThan(range['end']!)
          .sortBySlabNumber()
          .findAll();

      state = slabs;
    } finally {
      if (!_initializedCompleter.isCompleted) {
        _initializedCompleter.complete();
      }
    }
  }

  Future<void> logSlab({
    required int slabNumber,
    required String comment,
    required int productivityScore,
  }) async {
    final now = DateTime.now();

    // Get the waking day start
    final wakingDayStart = TimeUtils.getWakingDayStart(
      now,
      userSettings.wakingStartMinutes,
    );

    // Get slab time range
    final slabTimes = TimeUtils.getSlabTimeRange(
      slabNumber,
      wakingDayStart,
      userSettings.wakingStartMinutes,
      userSettings.slabDurationMinutes,
    );

    final review = SlabReview()
      ..slabNumber = slabNumber
      ..slabStartTime = slabTimes['start']!
      ..slabEndTime = slabTimes['end']!
      ..comment = comment
      ..productivityScore = productivityScore
      ..dateDay =
          wakingDayStart; // Store the waking day start, not current day!

    await isar.writeTxn(() async {
      // Delete existing review for this slab (if any)
      final existing = await isar.slabReviews
          .filter()
          .slabNumberEqualTo(slabNumber)
          .and()
          .dateDayEqualTo(wakingDayStart)
          .findFirst();

      if (existing != null) {
        await isar.slabReviews.delete(existing.id);
      }

      // Save new review
      await isar.slabReviews.put(review);
    });

    await _loadTodaysSlabs();
  }

  int getCurrentSlabNumber() {
    final now = DateTime.now();
    return TimeUtils.getCurrentSlabNumber(
      now,
      userSettings.wakingStartMinutes,
      userSettings.wakingEndMinutes,
      userSettings.slabDurationMinutes,
    );
  }

  int getTotalSlabsPerDay() {
    return TimeUtils.getTotalSlabsInDay(
      userSettings.wakingStartMinutes,
      userSettings.wakingEndMinutes,
      userSettings.slabDurationMinutes,
    );
  }

  /// Get all slabs for a specific date (waking day)
  Future<Map<int, SlabReview?>> getAllSlabsForDate(
    DateTime wakingDayStart,
  ) async {
    final range = TimeUtils.getWakingDayRange(
      wakingDayStart,
      userSettings.wakingStartMinutes,
      userSettings.wakingEndMinutes,
    );

    final slabs = await isar.slabReviews
        .where()
        .filter()
        .slabStartTimeGreaterThan(range['start']!, include: true)
        .and()
        .slabStartTimeLessThan(range['end']!)
        .findAll();

    // Create map with all slab numbers
    final totalSlabs = getTotalSlabsPerDay();
    final slabMap = <int, SlabReview?>{};

    for (int i = 1; i <= totalSlabs; i++) {
      slabMap[i] = null;
    }

    // Fill in logged slabs
    for (final slab in slabs) {
      slabMap[slab.slabNumber] = slab;
    }

    return slabMap;
  }

  /// Get unlogged slabs for today
  Future<List<int>> getUnloggedSlabs() async {
    final now = DateTime.now();
    final currentSlabNumber = getCurrentSlabNumber();
    final totalSlabs = getTotalSlabsPerDay();

    // Clamp to valid range: only include slabs within the current waking period
    final maxSlabToCheck = currentSlabNumber.clamp(0, totalSlabs);

    final allSlabs = await getAllSlabsForDate(
      TimeUtils.getWakingDayStart(now, userSettings.wakingStartMinutes),
    );

    final unlogged = <int>[];
    for (int i = 1; i <= maxSlabToCheck; i++) {
      if (allSlabs[i] == null) {
        unlogged.add(i);
      }
    }

    return unlogged;
  }

  /// Load slabs for a specific date
  Future<void> loadSlabsForDate(DateTime wakingDayStart) async {
    final slabs = await getAllSlabsForDate(wakingDayStart);
    state = slabs.values.whereType<SlabReview>().toList();
  }
}

final slabInitializationProvider = FutureProvider<void>((ref) async {
  await ref.watch(userSettingsInitializationProvider.future);

  final settings = ref.watch(userSettingsProvider);
  if (settings == null) {
    return;
  }

  final notifier = ref.watch(slabProvider(settings).notifier);
  await notifier.initialized;
});
