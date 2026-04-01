import 'package:isar/isar.dart';

part 'user_settings.g.dart';

@collection
class UserSettings {
  Id id = Isar.autoIncrement;
  late String name;

  late int wakingStartMinutes;
  late int wakingEndMinutes;

  late int slabDurationMinutes;
  late String notificationFrequency;
  late DateTime onboardingCompletedAt;

  late bool backupEnabled;
  late DateTime? lastBackupTime;
  late String? cloudEmail;

  String get wakingStartTime {
    final hours = wakingStartMinutes ~/ 60;
    final minutes = wakingStartMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  String get wakingEndTime {
    final hours = wakingEndMinutes ~/ 60;
    final minutes = wakingEndMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  int get totalWakingMinutes {
    int diff = wakingEndMinutes - wakingStartMinutes;
    if (diff < 0) diff += 1440;
    return diff;
  }

  int get totalSlabsPerDay {
    return (totalWakingMinutes / slabDurationMinutes).floor();
  }
}
