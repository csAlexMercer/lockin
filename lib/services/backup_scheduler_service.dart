import 'package:workmanager/workmanager.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_settings.dart';
import '../models/slab_review.dart';
import 'app_user_service.dart';
import 'registry_service.dart';
import 'backup_service.dart';

// Background task callback
@pragma('vm:entry-point')
void backupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      print('🔄 Background backup task started');

      // Initialize Firebase
      await Firebase.initializeApp();

      // Initialize services
      final prefs = await SharedPreferences.getInstance();
      final appUserService = AppUserService(prefs);
      final registryService = RegistryService(appUserService, prefs);
      final backupService = BackupService(appUserService, registryService);

      // Check if backup is enabled
      if (!appUserService.backupEnabled) {
        print('ℹ️ Backup not enabled, skipping');
        return Future.value(true);
      }

      // Open Isar database
      final dir = await getApplicationDocumentsDirectory();
      final isar = await Isar.open(
        [UserSettingsSchema, SlabReviewSchema],
        directory: dir.path,
      );

      // Create backup
      await backupService.createBackup(isar);

      // Close Isar
      await isar.close();

      print('✅ Background backup completed');
      return Future.value(true);
    } catch (e) {
      print('❌ Background backup failed: $e');
      return Future.value(false);
    }
  });
}

class BackupSchedulerService {
  /// Initialize weekly backup scheduler
  static Future<void> initialize() async {
    await Workmanager().initialize(
      backupCallbackDispatcher,
      isInDebugMode: false, // Set to false in production
    );

    print('✅ Backup scheduler initialized');
  }

  /// Schedule weekly backup
  static Future<void> scheduleWeeklyBackup() async {
    await Workmanager().registerPeriodicTask(
      'weekly-backup',
      'weeklyBackupTask',
      frequency: const Duration(days: 7),
      initialDelay: const Duration(hours: 1), // First backup after 1 hour
      constraints: Constraints(
        networkType: NetworkType.connected, // Require internet
        requiresCharging: false,
        requiresDeviceIdle: false,
      ),
    );

    print('📅 Weekly backup scheduled');
  }

  /// Cancel weekly backup
  static Future<void> cancelWeeklyBackup() async {
    await Workmanager().cancelByUniqueName('weekly-backup');
    print('🚫 Weekly backup cancelled');
  }

  /// Trigger immediate backup (for testing or manual backup)
  static Future<void> triggerImmediateBackup() async {
    await Workmanager().registerOneOffTask(
      'immediate-backup',
      'immediateBackupTask',
      initialDelay: const Duration(seconds: 5),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );

    print('⚡ Immediate backup triggered');
  }
}