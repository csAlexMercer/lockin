import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'app_user_service.dart';

class RegistryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AppUserService _appUserService;
  final SharedPreferences _prefs;

  static const String _pendingRegistryKey = 'pending_registry';

  RegistryService(this._appUserService, this._prefs);

  /// Create registry after onboarding (background operation)
  Future<void> createRegistryAfterOnboarding({
    required String name,
    String? email,
  }) async {
    final appUserId = await _appUserService.getOrCreateAppUserId();
    final deviceInfo = await _appUserService.getDeviceInfo();

    final registryData = {
      'appUserId': appUserId,
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'platform': deviceInfo['platform'],
      'appVersion': deviceInfo['appVersion'],
      'deviceInfo': {
        'model': deviceInfo['model'],
        'osVersion': deviceInfo['osVersion'],
      },
      'emailStatus': email == null ? 'notProvided' : 'providedUnverified',
      'email': email,
      'backupStatus': 'disabled',
      'firebaseUid': null,
      'lastBackupTime': null,
    };

    try {
      await _firestore.collection('app_users').doc(appUserId).set(registryData);
      print('✅ Registry created for appUserId: $appUserId');
      
      // Save email status locally
      if (email != null) {
        await _appUserService.setEmail(email);
        await _appUserService.setEmailStatus('providedUnverified');
      }

      // Clear any pending registry
      await _prefs.remove(_pendingRegistryKey);
    } catch (e) {
      print('❌ Failed to create registry (offline?): $e');
      // Queue for later when internet available
      await _queueRegistryCreate(registryData);
    }
  }

  /// Queue registry creation for when internet is available
  Future<void> _queueRegistryCreate(Map<String, dynamic> data) async {
    // Remove server timestamp (can't serialize)
    data.remove('createdAt');
    data.remove('updatedAt');
    
    final jsonData = jsonEncode(data);
    await _prefs.setString(_pendingRegistryKey, jsonData);
    print('📋 Registry creation queued for later');
  }

  /// Process pending registry (call on app start if internet available)
  Future<void> processPendingRegistry() async {
    final pendingData = _prefs.getString(_pendingRegistryKey);
    if (pendingData == null) return;

    try {
      final data = jsonDecode(pendingData) as Map<String, dynamic>;
      final appUserId = data['appUserId'] as String;

      // Add timestamps
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore.collection('app_users').doc(appUserId).set(data);
      await _prefs.remove(_pendingRegistryKey);
      print('✅ Pending registry processed successfully');
    } catch (e) {
      print('❌ Failed to process pending registry: $e');
      // Will retry on next app start
    }
  }

  /// Update email in registry
  Future<void> updateEmail(String email, String emailStatus) async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return;

    await _firestore.collection('app_users').doc(appUserId).update({
      'email': email,
      'emailStatus': emailStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _appUserService.setEmail(email);
    await _appUserService.setEmailStatus(emailStatus);
    print('✅ Email updated in registry: $email ($emailStatus)');
  }

  /// Update email status only
  Future<void> updateEmailStatus(String status) async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return;

    await _firestore.collection('app_users').doc(appUserId).update({
      'emailStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _appUserService.setEmailStatus(status);
    print('✅ Email status updated to: $status');
  }

  /// Update backup status
  Future<void> updateBackupStatus(String status) async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return;

    await _firestore.collection('app_users').doc(appUserId).update({
      'backupStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print('✅ Backup status updated to: $status');
  }

  /// Link Firebase UID to registry (when backup is enabled)
  Future<void> linkFirebaseUid(String firebaseUid) async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return;

    await _firestore.collection('app_users').doc(appUserId).update({
      'firebaseUid': firebaseUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _appUserService.setFirebaseUid(firebaseUid);
    print('✅ Firebase UID linked in registry');
  }

  /// Get registry data
  Future<Map<String, dynamic>?> getRegistry() async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return null;

    final doc = await _firestore.collection('app_users').doc(appUserId).get();
    return doc.data();
  }

  /// Find registry by verified email
  Future<Map<String, dynamic>?> findRegistryByEmail(String email) async {
    final querySnapshot = await _firestore
        .collection('app_users')
        .where('email', isEqualTo: email)
        .where('emailStatus', isEqualTo: 'verifiedAndLinked')
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    return querySnapshot.docs.first.data();
  }

  /// Check if email exists in registry (any status)
  Future<bool> emailExists(String email) async {
    final querySnapshot = await _firestore
        .collection('app_users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    return querySnapshot.docs.isNotEmpty;
  }

  /// Update last backup time
  Future<void> updateLastBackupTime() async {
    final appUserId = _appUserService.appUserId;
    if (appUserId == null) return;

    await _firestore.collection('app_users').doc(appUserId).update({
      'lastBackupTime': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print('✅ Last backup time updated');
  }
}