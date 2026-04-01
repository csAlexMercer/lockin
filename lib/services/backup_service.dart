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
import 'package:firebase_auth/firebase_auth.dart';

class BackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AppUserService _appUserService;
  final RegistryService _registryService;

  BackupService(this._appUserService, this._registryService);

  /// Create backup and upload to Firebase
  Future<void> createBackup(Isar isar) async {
    final firebaseUid = _appUserService.firebaseUid;
    if (firebaseUid == null) {
      throw Exception('Firebase UID not found. Enable backup first.');
    }

    try {
      print('🔄 Starting backup process...');
      
      // Update status to syncing
      await _registryService.updateBackupStatus('syncing');

      // 1. Export Isar to JSON
      final backupJson = await _exportIsarToJson(isar);
      
      // 2. Generate backup ID (timestamp-based)
      final backupId = DateTime.now().toIso8601String();
      
      // 3. Save JSON to temp file
      final tempDir = await getTemporaryDirectory();
      final backupFile = File('${tempDir.path}/backup_$backupId.json');
      await backupFile.writeAsString(jsonEncode(backupJson));
      
      final fileSize = await backupFile.length();
      print('📦 Backup file created: ${fileSize / 1024} KB');

      // 4. Upload to Firebase Storage
      final storagePath = 'backups/$firebaseUid/backup_$backupId.json';
      final storageRef = _storage.ref().child(storagePath);
      
      await storageRef.putFile(
        backupFile,
        SettableMetadata(
          contentType: 'application/json',
          customMetadata: {
            'backupId': backupId,
            'appUserId': _appUserService.appUserId ?? '',
          },
        ),
      );
      
      print('☁️ Backup uploaded to Firebase Storage');

      // 5. Update metadata in Firestore
      await _updateBackupMetadata(
        firebaseUid: firebaseUid,
        backupId: backupId,
        storagePath: storagePath,
        size: fileSize,
        slabCount: backupJson['slabReviews'].length,
        settingsCount: 1,
      );

      // 6. Clean up old backups (keep only 3 most recent)
      await _cleanupOldBackups(firebaseUid);

      // 7. Update registry
      await _registryService.updateLastBackupTime();
      await _registryService.updateBackupStatus('linkedIdle');

      // 8. Delete temp file
      await backupFile.delete();

      print('✅ Backup completed successfully');
    } catch (e, stackTrace) {
      print('❌ Backup failed: $e');
      print('Stack trace: $stackTrace');
      
      // Update status to error
      await _registryService.updateBackupStatus('error');
      
      rethrow;
    }
  }

  /// Export Isar database to JSON (logical export)
  Future<Map<String, dynamic>> _exportIsarToJson(Isar isar) async {
    print('📊 Exporting Isar database to JSON...');

    // Get user settings
    final userSettings = await isar.userSettings.where().findFirst();
    
    if (userSettings == null) {
      throw Exception('User settings not found');
    }

    // Get all slab reviews
    final slabReviews = await isar.slabReviews.where().findAll();

    // Calculate statistics
    final totalSlabs = slabReviews.length;
    final averageProductivity = slabReviews.isEmpty
        ? 0.0
        : slabReviews.fold<int>(0, (sum, slab) => sum + slab.productivityScore) /
            totalSlabs;
    
    // Get unique days
    final uniqueDays = <String>{};
    for (final slab in slabReviews) {
      uniqueDays.add(slab.dateDay.toIso8601String().split('T')[0]);
    }

    // Build JSON structure
    final backupJson = {
      'backupMetadata': {
        'backupId': DateTime.now().toIso8601String(),
        'appUserId': _appUserService.appUserId,
        'timestamp': DateTime.now().toIso8601String(),
        'appVersion': (await _appUserService.getDeviceInfo())['appVersion'],
        'platform': (await _appUserService.getDeviceInfo())['platform'],
      },
      'userSettings': {
        'name': userSettings.name,
        'wakingStartMinutes': userSettings.wakingStartMinutes,
        'wakingEndMinutes': userSettings.wakingEndMinutes,
        'slabDurationMinutes': userSettings.slabDurationMinutes,
        'notificationFrequency': userSettings.notificationFrequency,
        'backupEnabled': userSettings.backupEnabled,
        'lastBackupTime': userSettings.lastBackupTime?.toIso8601String(),
        'cloudEmail': userSettings.cloudEmail,
      },
      'slabReviews': slabReviews.map((slab) => {
        'slabNumber': slab.slabNumber,
        'slabStartTime': slab.slabStartTime.toIso8601String(),
        'slabEndTime': slab.slabEndTime.toIso8601String(),
        'comment': slab.comment,
        'productivityScore': slab.productivityScore,
        'dateDay': slab.dateDay.toIso8601String(),
      }).toList(),
      'statistics': {
        'totalSlabs': totalSlabs,
        'averageProductivity': averageProductivity,
        'totalDays': uniqueDays.length,
      },
    };

    print('✅ Exported ${slabReviews.length} slab reviews');
    return backupJson;
  }

  /// Update backup metadata in Firestore
  Future<void> _updateBackupMetadata({
    required String firebaseUid,
    required String backupId,
    required String storagePath,
    required int size,
    required int slabCount,
    required int settingsCount,
  }) async {
    final metadataRef = _firestore.collection('backup_metadata').doc(firebaseUid);
    final metadataDoc = await metadataRef.get();

    final newBackup = {
      'backupId': backupId,
      'timestamp': FieldValue.serverTimestamp(),
      'slabCount': slabCount,
      'settingsCount': settingsCount,
      'size': size,
      'storagePath': storagePath,
    };

    if (metadataDoc.exists) {
      // Get existing backups
      final existingData = metadataDoc.data() as Map<String, dynamic>;
      final existingBackups = List<Map<String, dynamic>>.from(
        existingData['backups'] ?? [],
      );

      // Add new backup at the beginning
      existingBackups.insert(0, newBackup);

      // Update document
      await metadataRef.update({
        'backups': existingBackups,
        'lastBackupTime': FieldValue.serverTimestamp(),
        'lastBackupStatus': 'success',
      });
    } else {
      // Create new metadata document
      await metadataRef.set({
        'backups': [newBackup],
        'lastBackupTime': FieldValue.serverTimestamp(),
        'lastBackupStatus': 'success',
      });
    }

    print('✅ Backup metadata updated in Firestore');
  }

  /// Clean up old backups (keep only 3 most recent)
  Future<void> _cleanupOldBackups(String firebaseUid) async {
    final metadataRef = _firestore.collection('backup_metadata').doc(firebaseUid);
    final metadataDoc = await metadataRef.get();

    if (!metadataDoc.exists) return;

    final existingData = metadataDoc.data() as Map<String, dynamic>;
    final backups = List<Map<String, dynamic>>.from(
      existingData['backups'] ?? [],
    );

    // If more than 3 backups, delete the oldest ones
    if (backups.length > 3) {
      print('🗑️ Cleaning up old backups (keeping 3 most recent)...');

      // Get backups to delete (everything beyond the first 3)
      final backupsToDelete = backups.sublist(3);

      for (final backup in backupsToDelete) {
        try {
          final storagePath = backup['storagePath'] as String;
          final storageRef = _storage.ref().child(storagePath);
          await storageRef.delete();
          print('🗑️ Deleted old backup: ${backup['backupId']}');
        } catch (e) {
          print('⚠️ Failed to delete old backup: $e');
        }
      }

      // Update Firestore to keep only 3 most recent
      await metadataRef.update({
        'backups': backups.sublist(0, 3),
      });

      print('✅ Cleaned up ${backupsToDelete.length} old backup(s)');
    }
  }

  /// Get backup metadata
  Future<Map<String, dynamic>?> getBackupMetadata() async {
    final firebaseUid = _appUserService.firebaseUid;
    if (firebaseUid == null) return null;

    final metadataDoc = await _firestore
        .collection('backup_metadata')
        .doc(firebaseUid)
        .get();

    if (!metadataDoc.exists) return null;

    return metadataDoc.data();
  }

  /// Check if backup exists
  Future<bool> hasBackup() async {
    final metadata = await getBackupMetadata();
    return metadata != null && (metadata['backups'] as List).isNotEmpty;
  }

  /// Get latest backup info
  Future<Map<String, dynamic>?> getLatestBackupInfo() async {
    final metadata = await getBackupMetadata();
    if (metadata == null) return null;

    final backups = List<Map<String, dynamic>>.from(metadata['backups'] ?? []);
    if (backups.isEmpty) return null;

    return backups.first;
  }
}