import 'package:uuid/uuid.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:io';

class AppUserService {
  static const String _appUserIdKey = 'app_user_id';
  static const String _firebaseUidKey = 'firebase_uid';
  static const String _emailKey = 'email';
  static const String _emailStatusKey = 'email_status';
  static const String _backupEnabledKey = 'backup_enabled';

  final SharedPreferences _prefs;

  AppUserService(this._prefs);

  Future<String> getOrCreateAppUserId() async {
    String? appUserId = _prefs.getString(_appUserIdKey);
    if (appUserId == null) {
      appUserId = const Uuid().v4();
      await _prefs.setString(_appUserIdKey, appUserId);
      print('Generated new app user ID: $appUserId');
    }
    return appUserId;
  }

  String? get appUserId => _prefs.getString(_appUserIdKey);

  Future<void> replaceAppUserId(String newAppUserId) async {
    await _prefs.setString(_appUserIdKey, newAppUserId);
  }

  String? get firebaseUid => _prefs.getString(_firebaseUidKey);

  Future<void> setFirebaseUid(String uid) async {
    await _prefs.setString(_firebaseUidKey, uid);
  }

  String? get email => _prefs.getString(_emailKey);

  Future<void> setEmail(String? email) async {
    if(email == null) {
      await _prefs.remove(_emailKey);
    }else{
      await _prefs.setString(_emailKey, email);
    }
    
  }

  String? get emailStatus => _prefs.getString(_emailStatusKey) ?? 'notProvided';
  Future<void> setEmailStatus(String status) async {
    await _prefs.setString(_emailStatusKey, status);
  }

  bool get backupEnabled => _prefs.getBool(_backupEnabledKey) ?? false;
  Future<void> setBackupEnabled(bool enabled) async {
    await _prefs.setBool(_backupEnabledKey, enabled);
  }

  Future<Map<String, dynamic>> getDeviceInfo() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    final packageInfo = await PackageInfo.fromPlatform();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfoPlugin.androidInfo;
      return {
        'platform': 'android',
        'model': androidInfo.model,
        'osVersion': androidInfo.version.release,
        'appVersion': packageInfo.version,
      };
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfoPlugin.iosInfo;
      return {
        'platform': 'ios',
        'model': iosInfo.utsname.machine,
        'osVersion': iosInfo.systemVersion,
        'appVersion': packageInfo.version,
      };
    }
    return {'platform': 'unknown', 'appVersion': packageInfo.version};
  }

  Future<void> clearAll() async {
    await _prefs.remove(_appUserIdKey);
    await _prefs.remove(_firebaseUidKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_emailStatusKey);
    await _prefs.remove(_backupEnabledKey);
  }
}
