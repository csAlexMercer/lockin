import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../models/user_settings.dart';
import 'database_provider.dart';
import 'dart:async';

class UserSettingsNotifier extends StateNotifier<UserSettings?> {
  final Isar? isar;
  final Completer<void> _initializedCompleter = Completer<void>();

  Future<void> get initialized => _initializedCompleter.future;

  UserSettingsNotifier(this.isar) : super(null) {
    _loadSettings();
  }

  UserSettingsNotifier.uninitialized() : isar = null, super(null) {
    _initializedCompleter.complete();
  }

  Future<void> _loadSettings() async {
    if (isar == null) {
      if (!_initializedCompleter.isCompleted) {
        _initializedCompleter.complete();
      }
      return;
    }

    final settings = await isar!.userSettings.where().findFirst();
    state = settings;

    if (!_initializedCompleter.isCompleted) {
      _initializedCompleter.complete();
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    if (isar == null) return;

    await isar!.writeTxn(() async {
      await isar!.userSettings.put(settings);
    });
    state = settings;
    print("=== UserSettings Saved ===");
    print("ID: ${settings.id}");
    print("Name: ${settings.name}");
    print("Waking Start Minutes: ${settings.wakingStartMinutes}");
    print("Waking End Minutes: ${settings.wakingEndMinutes}");
    print("Slab Duration Minutes: ${settings.slabDurationMinutes}");
    print("Total Waking Minutes: ${settings.totalWakingMinutes}");
    print("Total Slabs Per Day: ${settings.totalSlabsPerDay}");
  }

  Future<void> updateName(String name) async {
    if (state == null) return;

    final updated = state!..name = name;
    await saveSettings(updated);
  }

  Future<void> updateWakingHours(int startMinutes, int endMinutes) async {
    if (state == null) return;

    final updated = state!
      ..wakingStartMinutes = startMinutes
      ..wakingEndMinutes = endMinutes;
    await saveSettings(updated);
  }

  Future<void> updateSlabDuration(int durationMinutes) async {
    if (state == null) return;

    final updated = state!..slabDurationMinutes = durationMinutes;
    await saveSettings(updated);
  }

  Future<void> updateNotificationFrequency(String frequency) async {
    if (state == null) return;

    final updated = state!..notificationFrequency = frequency;
    await saveSettings(updated);
  }

  bool get isOnboardingComplete => state != null;
}

final userSettingsProvider =
    StateNotifierProvider<UserSettingsNotifier, UserSettings?>((ref) {
      final isar = ref
          .watch(isarProvider)
          .maybeWhen(data: (isar) => isar, orElse: () => null);

      if (isar == null) {
        return UserSettingsNotifier.uninitialized();
      }

      return UserSettingsNotifier(isar);
    });

final userSettingsInitializationProvider = FutureProvider<void>((ref) async {
  await ref.watch(isarProvider.future);
  final notifier = ref.watch(userSettingsProvider.notifier);
  await notifier.initialized;
});
