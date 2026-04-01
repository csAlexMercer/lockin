import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_settings.dart';
import '../models/slab_review.dart';
import 'auth_service.dart';

class CloudSyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _authService = AuthService();

  /// Upload user settings to Firestore
  Future<void> uploadSettings(UserSettings settings) async {
    final userId = _authService.userId;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('user_settings').doc(userId).set({
      'name': settings.name,
      'wakingStartMinutes': settings.wakingStartMinutes,
      'wakingEndMinutes': settings.wakingEndMinutes,
      'slabDurationMinutes': settings.slabDurationMinutes,
      'notificationFrequency': settings.notificationFrequency,
      'backupEnabled': settings.backupEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print('✅ Settings uploaded to cloud');
  }

  /// Download user settings from Firestore
  Future<Map<String, dynamic>?> downloadSettings() async {
    final userId = _authService.userId;
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore.collection('user_settings').doc(userId).get();

    if (doc.exists) {
      print('✅ Settings downloaded from cloud');
      return doc.data();
    }

    print('ℹ️ No cloud settings found');
    return null;
  }

  /// Backup entire Isar database to Firebase Storage
  Future<void> backupDatabase(Isar isar) async {
    final userId = _authService.userId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      print('🔄 Starting database backup...');

      // Get temp directory
      final tempDir = await getTemporaryDirectory();
      final backupPath = '${tempDir.path}/backup.isar';

      // Copy Isar database to temp file
      await isar.copyToFile(backupPath);

      final backupFile = File(backupPath);
      final fileSize = await backupFile.length();

      print('📦 Backup file created: ${fileSize / 1024 / 1024} MB');

      // Upload to Firebase Storage
      final storageRef = _storage.ref().child('backups/$userId/backup.isar');
      await storageRef.putFile(backupFile);

      print('☁️ Backup uploaded to cloud');

      // Get slab count
      final slabCount = await isar.slabReviews.count();

      // Update metadata in Firestore
      await _firestore.collection('backup_metadata').doc(userId).set({
        'backupSize': fileSize,
        'backupDate': FieldValue.serverTimestamp(),
        'slabCount': slabCount,
        'storagePath': 'backups/$userId/backup.isar',
      });

      // Update last backup time in settings
      await _firestore.collection('user_settings').doc(userId).update({
        'lastBackupTime': FieldValue.serverTimestamp(),
      });

      // Delete temp file
      await backupFile.delete();

      print('✅ Database backup completed');
    } catch (e) {
      print('❌ Backup failed: $e');
      throw Exception('Backup failed: $e');
    }
  }

  /// Restore database from Firebase Storage
  Future<void> restoreDatabase(Isar isar) async {
    final userId = _authService.userId;
    if (userId == null) throw Exception('User not authenticated');

    try {
      print('🔄 Starting database restore...');

      // Check if backup exists
      final metadata = await _firestore
          .collection('backup_metadata')
          .doc(userId)
          .get();

      if (!metadata.exists) {
        print('ℹ️ No backup found in cloud');
        return;
      }

      // Download from Firebase Storage
      final storageRef = _storage.ref().child('backups/$userId/backup.isar');
      
      // Get temp directory
      final tempDir = await getTemporaryDirectory();
      final downloadPath = '${tempDir.path}/downloaded_backup.isar';

      final downloadFile = File(downloadPath);
      await storageRef.writeToFile(downloadFile);

      print('📥 Backup downloaded from cloud');

      // Close current Isar instance
      await isar.close();

      // Replace local database with downloaded backup
      final appDir = await getApplicationDocumentsDirectory();
      final localDbPath = '${appDir.path}/default.isar';
      
      // Delete old database
      final localDbFile = File(localDbPath);
      if (await localDbFile.exists()) {
        await localDbFile.delete();
      }

      // Copy backup to database location
      await downloadFile.copy(localDbPath);

      // Delete temp file
      await downloadFile.delete();

      print('✅ Database restored from cloud');
    } catch (e) {
      print('❌ Restore failed: $e');
      throw Exception('Restore failed: $e');
    }
  }

  /// Check if cloud backup exists
  Future<bool> hasCloudBackup() async {
    final userId = _authService.userId;
    if (userId == null) return false;

    final metadata = await _firestore
        .collection('backup_metadata')
        .doc(userId)
        .get();

    return metadata.exists;
  }

  /// Get backup metadata
  Future<Map<String, dynamic>?> getBackupMetadata() async {
    final userId = _authService.userId;
    if (userId == null) return null;

    final doc = await _firestore
        .collection('backup_metadata')
        .doc(userId)
        .get();

    return doc.data();
  }

  /// Schedule weekly backup (call this when backup is enabled)
  Future<void> scheduleWeeklyBackup(Isar isar) async {
    // This will be implemented with WorkManager or similar
    // For now, you can trigger manually or on app start
    print('📅 Weekly backup scheduled');
  }
}