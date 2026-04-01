import 'package:firebase_auth/firebase_auth.dart';
import 'package:isar/isar.dart';
import 'app_user_service.dart';
import 'registry_service.dart';
import 'backup_service.dart';
import 'email_verification_service.dart';

class EnableBackupService {
  final AppUserService _appUserService;
  final RegistryService _registryService;
  final BackupService _backupService;
  final EmailVerificationService _emailVerificationService;

  EnableBackupService(
    this._appUserService,
    this._registryService,
    this._backupService,
    this._emailVerificationService,
  );

  /// Enable backup (creates Firebase UID and first backup)
  Future<void> enableBackup(Isar isar) async {
    try {
      print('🔄 Enabling backup...');

      // 1. Ensure email is verified
      final emailStatus = _appUserService.emailStatus;
      if (emailStatus != 'verifiedAndLinked') {
        throw Exception('Email must be verified before enabling backup');
      }

      // 2. Get or create Firebase UID
      String firebaseUid;
      
      final currentFirebaseUid = _emailVerificationService.currentFirebaseUid;
      if (currentFirebaseUid != null) {
        // Already has Firebase Auth account
        firebaseUid = currentFirebaseUid;
        print('✅ Using existing Firebase UID: $firebaseUid');
      } else {
        // This shouldn't happen if email is verified, but handle it
        throw Exception('Firebase UID not found. Please verify email again.');
      }

      // 3. Link Firebase UID to registry
      await _registryService.linkFirebaseUid(firebaseUid);
      print('✅ Firebase UID linked to registry');

      // 4. Update backup status
      await _registryService.updateBackupStatus('linkedIdle');
      
      // 5. Mark backup as enabled locally
      await _appUserService.setBackupEnabled(true);

      // 6. Create first backup immediately
      print('📦 Creating first backup...');
      await _backupService.createBackup(isar);
      print('✅ First backup created');

      print('✅ Backup enabled successfully');
    } catch (e, stackTrace) {
      print('❌ Failed to enable backup: $e');
      print('Stack trace: $stackTrace');
      
      // Revert backup status on error
      await _registryService.updateBackupStatus('error');
      
      rethrow;
    }
  }

  /// Disable backup
  Future<void> disableBackup() async {
    await _appUserService.setBackupEnabled(false);
    await _registryService.updateBackupStatus('disabled');
    print('✅ Backup disabled');
  }
}