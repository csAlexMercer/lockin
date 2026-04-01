import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_settings.dart';
import '../models/slab_review.dart';
import 'app_user_service.dart';
import 'registry_service.dart';

class RestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AppUserService _appUserService;
  final RegistryService _registryService;

  RestoreService(this._appUserService, this._registryService);

  /// Restore data from backup
  Future<void> restoreFromBackup({
    required String email,
    required Isar isar,
  }) async {
    try {
      print('🔄 Starting restore process...');

      // 1. Find registry by email
      final registry = await _registryService.findRegistryByEmail(email);
      
      if (registry == null) {
        throw Exception('No backup found for this email');
      }

      final firebaseUid = registry['firebaseUid'] as String?;
      if (firebaseUid == null) {
        throw Exception('No Firebase UID found. Backup not enabled for this account.');
      }

      // 2. Get latest backup metadata
      final metadataDoc = await _firestore
          .collection('backup_metadata')
          .doc(firebaseUid)
          .get();

      if (!metadataDoc.exists) {
        throw Exception('No backup metadata found');
      }

      final metadata = metadataDoc.data() as Map<String, dynamic>;
      final backups = List<Map<String, dynamic>>.from(metadata['backups'] ?? []);

      if (backups.isEmpty) {
        throw Exception('No backups available');
      }

      final latestBackup = backups.first;
      final storagePath = latestBackup['storagePath'] as String;

      print('📥 Downloading backup: ${latestBackup['backupId']}');

      // 3. Download backup from Firebase Storage
      final storageRef = _storage.ref().child(storagePath);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/restore_backup.json');

      await storageRef.writeToFile(tempFile);
      print('✅ Backup downloaded');

      // 4. Read and parse JSON
      final jsonString = await tempFile.readAsString();
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

      // 5. Import to Isar database
      await _importJsonToIsar(isar, backupData);

      // 6. Replace local appUserId with the one from backup
      final backupAppUserId = backupData['backupMetadata']['appUserId'] as String;
      await _appUserService.replaceAppUserId(backupAppUserId);

      // 7. Store Firebase UID locally
      await _appUserService.setFirebaseUid(firebaseUid);

      // 8. Store email locally
      await _appUserService.setEmail(email);
      await _appUserService.setEmailStatus('verifiedAndLinked');

      // 9. Update backup enabled status
      await _appUserService.setBackupEnabled(true);

      // 10. Delete temp file
      await tempFile.delete();

      print('✅ Restore completed successfully');
      print('📊 Restored ${latestBackup['slabCount']} slab reviews');
    } catch (e, stackTrace) {
      print('❌ Restore failed: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Import JSON data to Isar database
  Future<void> _importJsonToIsar(
    Isar isar,
    Map<String, dynamic> backupData,
  ) async {
    print('📊 Importing JSON to Isar database...');

    // Clear existing data
    await isar.writeTxn(() async {
      await isar.userSettings.clear();
      await isar.slabReviews.clear();
    });

    print('🗑️ Cleared existing data');

    // Import user settings
    final settingsData = backupData['userSettings'] as Map<String, dynamic>;
    final userSettings = UserSettings()
      ..name = settingsData['name'] as String
      ..wakingStartMinutes = settingsData['wakingStartMinutes'] as int
      ..wakingEndMinutes = settingsData['wakingEndMinutes'] as int
      ..slabDurationMinutes = settingsData['slabDurationMinutes'] as int
      ..notificationFrequency = settingsData['notificationFrequency'] as String
      ..backupEnabled = settingsData['backupEnabled'] as bool? ?? true
      ..lastBackupTime = settingsData['lastBackupTime'] != null
          ? DateTime.parse(settingsData['lastBackupTime'] as String)
          : null
      ..cloudEmail = settingsData['cloudEmail'] as String?;

    await isar.writeTxn(() async {
      await isar.userSettings.put(userSettings);
    });

    print('✅ Imported user settings');

    // Import slab reviews
    final slabReviewsData = List<Map<String, dynamic>>.from(
      backupData['slabReviews'] ?? [],
    );

    final slabReviews = <SlabReview>[];
    for (final slabData in slabReviewsData) {
      final slab = SlabReview()
        ..slabNumber = slabData['slabNumber'] as int
        ..slabStartTime = DateTime.parse(slabData['slabStartTime'] as String)
        ..slabEndTime = DateTime.parse(slabData['slabEndTime'] as String)
        ..comment = slabData['comment'] as String
        ..productivityScore = slabData['productivityScore'] as int
        ..dateDay = DateTime.parse(slabData['dateDay'] as String);

      slabReviews.add(slab);
    }

    // Batch insert for better performance
    await isar.writeTxn(() async {
      await isar.slabReviews.putAll(slabReviews);
    });

    print('✅ Imported ${slabReviews.length} slab reviews');

    // Verify statistics
    final stats = backupData['statistics'] as Map<String, dynamic>?;
    if (stats != null) {
      print('📈 Backup statistics:');
      print('   Total slabs: ${stats['totalSlabs']}');
      print('   Average productivity: ${stats['averageProductivity']}');
      print('   Total days: ${stats['totalDays']}');
    }
  }

  /// Check if backup exists for email
  Future<bool> hasBackupForEmail(String email) async {
    try {
      final registry = await _registryService.findRegistryByEmail(email);
      if (registry == null) return false;

      final firebaseUid = registry['firebaseUid'] as String?;
      if (firebaseUid == null) return false;

      final metadataDoc = await _firestore
          .collection('backup_metadata')
          .doc(firebaseUid)
          .get();

      if (!metadataDoc.exists) return false;

      final metadata = metadataDoc.data() as Map<String, dynamic>;
      final backups = List.from(metadata['backups'] ?? []);

      return backups.isNotEmpty;
    } catch (e) {
      print('Error checking backup: $e');
      return false;
    }
  }
}