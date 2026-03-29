import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../models/user_settings.dart';
import '../utils/constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _exactAlarmPermissionPromptedThisSession = false;

  // Rolling window size - 4 notifications ahead
  static const int _notificationWindow = 4;

  // Base notification ID
  static const int _baseNotificationId = 1000;
  static const int _saturdayReminderNotificationId = 999;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/launcher_icon',
      );
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _initialized = true;
      print('✅ Notification service initialized');
    } catch (e, stackTrace) {
      print('❌ Error initializing notification service: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('📱 Notification tapped');
  }

  /// Request permissions
  Future<bool> requestPermissions() async {
    try {
      if (await Permission.notification.isGranted) {
        await _ensureExactAlarmPermission(promptIfMissing: true);
        return true;
      }
      final status = await Permission.notification.request();
      if (!status.isGranted) {
        return false;
      }

      await _ensureExactAlarmPermission(promptIfMissing: true);
      return true;
    } catch (e) {
      print('Error requesting permissions: $e');
      return false;
    }
  }

  /// Ensures exact alarms are enabled on Android when possible.
  /// Returns true when exact alarms can be scheduled.
  Future<bool> _ensureExactAlarmPermission({
    required bool promptIfMissing,
  }) async {
    final androidNotifications = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    // Non-Android platforms don't use Android exact alarm mode.
    if (androidNotifications == null) {
      return true;
    }

    final canScheduleExactNow =
        await androidNotifications.canScheduleExactNotifications() ?? false;
    if (canScheduleExactNow) {
      return true;
    }

    if (!promptIfMissing || _exactAlarmPermissionPromptedThisSession) {
      return false;
    }

    _exactAlarmPermissionPromptedThisSession = true;
    final requestResult =
        await androidNotifications.requestExactAlarmsPermission() ?? false;
    final canScheduleExactAfterPrompt =
        await androidNotifications.canScheduleExactNotifications() ?? false;

    print(
      '⏰ Exact alarm permission prompt result: $requestResult, enabled: $canScheduleExactAfterPrompt',
    );

    return canScheduleExactAfterPrompt;
  }

  /// Main method: Clear previous and schedule next 4 notifications
  /// Called when app starts or settings change
  Future<void> scheduleNotifications(UserSettings settings) async {
    try {
      final canUseExactAlarms = await _ensureExactAlarmPermission(
        promptIfMissing: true,
      );

      // ALWAYS clear previous notifications first
      await _clearSlabNotifications();
      print('🗑️ Cleared previous notifications');

      if (!canUseExactAlarms) {
        print(
          '⚠️ Exact alarms are disabled. Notifications will be inexact and may drift by a few minutes.',
        );
      }

      // Don't schedule if disabled
      if (settings.notificationFrequency == AppConstants.notifNone) {
        print('ℹ️ Notifications disabled');
        return;
      }

      // Schedule next 4 notifications based on current settings
      final now = DateTime.now();
      final notifications = _calculateNext4Notifications(settings, now);

      int scheduled = 0;
      for (
        int i = 0;
        i < notifications.length && i < _notificationWindow;
        i++
      ) {
        final notif = notifications[i];
        final notifTime = notif['time'] as DateTime;

        await _scheduleNotification(
          id: _baseNotificationId + i,
          title: notif['title'] as String,
          body: notif['body'] as String,
          scheduledTime: notifTime,
          payload: 'SLAB_REMINDER',
          useExactAlarm: canUseExactAlarms,
        );
        scheduled++;
      }

      print('✅ Scheduled $scheduled notifications');
    } catch (e, stackTrace) {
      print('❌ Error scheduling notifications: $e');
      print('Stack trace: $stackTrace');
    }
  }

  /// Calculate next 4 notifications based on current time and settings
  List<Map<String, dynamic>> _calculateNext4Notifications(
    UserSettings settings,
    DateTime now,
  ) {
    final notifications = <Map<String, dynamic>>[];
    DateTime searchFrom = now;

    while (notifications.length < _notificationWindow) {
      final nextTime = _findNextNotificationTime(settings, searchFrom);

      if (nextTime == null) {
        // No more notifications found - might be end of waking hours
        // Try next day
        final tomorrow = DateTime(
          searchFrom.year,
          searchFrom.month,
          searchFrom.day,
        ).add(const Duration(days: 1));
        final tomorrowWakingStart = tomorrow.add(
          Duration(minutes: settings.wakingStartMinutes),
        );

        searchFrom = tomorrowWakingStart;
        continue;
      }

      notifications.add({
        'time': nextTime,
        'title': _getNotificationTitle(settings),
        'body': _getNotificationBody(settings),
      });

      // Search for next notification after this one
      searchFrom = nextTime.add(const Duration(minutes: 1));
    }

    return notifications;
  }

  /// Find the next notification time from a given starting point
  DateTime? _findNextNotificationTime(UserSettings settings, DateTime from) {
    // Determine which "day" we're in (based on waking start time)
    final wakingDay = _getWakingDayStart(from, settings.wakingStartMinutes);

    final wakingStart = wakingDay.add(
      Duration(minutes: settings.wakingStartMinutes),
    );
    final wakingEnd = wakingDay.add(
      Duration(minutes: settings.wakingEndMinutes),
    );

    // If waking end is "before" waking start (overnight), add a day
    final effectiveWakingEnd =
        settings.wakingEndMinutes < settings.wakingStartMinutes
        ? wakingEnd.add(const Duration(days: 1))
        : wakingEnd;

    // If we're before waking start, return waking start (or first notification time)
    if (from.isBefore(wakingStart)) {
      return _calculateFirstNotificationOfDay(settings, wakingStart);
    }

    // If we're after waking end, return null (try next day)
    if (from.isAfter(effectiveWakingEnd)) {
      return null;
    }

    // Calculate next notification based on frequency
    switch (settings.notificationFrequency) {
      case AppConstants.notifEverySlab:
        return _calculateNextSlabNotification(
          settings,
          from,
          wakingStart,
          effectiveWakingEnd,
        );

      case AppConstants.notifHourly:
        return _calculateNextHourlyNotification(from, effectiveWakingEnd);

      case AppConstants.notifEvery2Hours:
        return _calculateNext2HourlyNotification(from, effectiveWakingEnd);

      case AppConstants.notifEndOfDay:
        return from.isBefore(effectiveWakingEnd) ? effectiveWakingEnd : null;

      default:
        return null;
    }
  }

  /// Get the waking day start (the day that contains this moment's waking period)
  DateTime _getWakingDayStart(DateTime moment, int wakingStartMinutes) {
    final todayWakingStart = DateTime(
      moment.year,
      moment.month,
      moment.day,
    ).add(Duration(minutes: wakingStartMinutes));

    // If current moment is before today's waking start, we're in yesterday's waking period
    if (moment.isBefore(todayWakingStart)) {
      return DateTime(
        moment.year,
        moment.month,
        moment.day,
      ).subtract(const Duration(days: 1));
    }

    return DateTime(moment.year, moment.month, moment.day);
  }

  /// Calculate first notification of the day
  DateTime _calculateFirstNotificationOfDay(
    UserSettings settings,
    DateTime wakingStart,
  ) {
    switch (settings.notificationFrequency) {
      case AppConstants.notifEverySlab:
        return wakingStart.add(Duration(minutes: settings.slabDurationMinutes));

      case AppConstants.notifHourly:
        final hour = wakingStart.hour + (wakingStart.minute > 0 ? 1 : 0);
        return DateTime(
          wakingStart.year,
          wakingStart.month,
          wakingStart.day,
          hour,
          0,
        );

      case AppConstants.notifEvery2Hours:
        final hour = ((wakingStart.hour + 2) ~/ 2) * 2;
        return DateTime(
          wakingStart.year,
          wakingStart.month,
          wakingStart.day,
          hour,
          0,
        );

      default:
        return wakingStart;
    }
  }

  /// Calculate next slab notification
  DateTime? _calculateNextSlabNotification(
    UserSettings settings,
    DateTime from,
    DateTime wakingStart,
    DateTime wakingEnd,
  ) {
    DateTime nextSlabEnd = wakingStart.add(
      Duration(minutes: settings.slabDurationMinutes),
    );

    while (nextSlabEnd.isBefore(from) || nextSlabEnd.isAtSameMomentAs(from)) {
      nextSlabEnd = nextSlabEnd.add(
        Duration(minutes: settings.slabDurationMinutes),
      );
    }

    return nextSlabEnd.isAfter(wakingEnd) ? null : nextSlabEnd;
  }

  /// Calculate next hourly notification
  DateTime? _calculateNextHourlyNotification(
    DateTime from,
    DateTime wakingEnd,
  ) {
    final nextHour = DateTime(
      from.year,
      from.month,
      from.day,
      from.hour + (from.minute > 0 ? 1 : 0),
      0,
    );

    return nextHour.isAfter(wakingEnd) ? null : nextHour;
  }

  /// Calculate next 2-hourly notification
  DateTime? _calculateNext2HourlyNotification(
    DateTime from,
    DateTime wakingEnd,
  ) {
    int nextEvenHour = ((from.hour + 2) ~/ 2) * 2;
    if (from.minute > 0) {
      nextEvenHour = ((from.hour + 3) ~/ 2) * 2;
    }

    final next2Hour = DateTime(
      from.year,
      from.month,
      from.day,
      nextEvenHour,
      0,
    );
    return next2Hour.isAfter(wakingEnd) ? null : next2Hour;
  }

  /// Get notification title
  String _getNotificationTitle(UserSettings settings) {
    switch (settings.notificationFrequency) {
      case AppConstants.notifEverySlab:
        return 'Time to Log Your Slab!';
      case AppConstants.notifHourly:
        return 'Hourly Check-in';
      case AppConstants.notifEvery2Hours:
        return 'Time to Check In';
      case AppConstants.notifEndOfDay:
        return 'End of Day Review';
      default:
        return 'Slab Tracker Reminder';
    }
  }

  /// Get notification body
  String _getNotificationBody(UserSettings settings) {
    switch (settings.notificationFrequency) {
      case AppConstants.notifEverySlab:
        return 'How productive was this slab?';
      case AppConstants.notifHourly:
        return 'Log your productivity for the past hour';
      case AppConstants.notifEvery2Hours:
        return 'Log your productivity for the past 2 hours';
      case AppConstants.notifEndOfDay:
        return 'Log your productivity for today';
      default:
        return 'Time to log your productivity';
    }
  }

  /// Schedule a single notification
  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required bool useExactAlarm,
    String? payload,
  }) async {
    final scheduledTZ = tz.TZDateTime.from(scheduledTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'slab_tracker_channel',
      'Slab Reminders',
      channelDescription: 'Notifications to remind you to log your slabs',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/launcher_icon',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTZ,
      notificationDetails,
      androidScheduleMode: useExactAlarm
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );

    print('📅 Scheduled notification for ${scheduledTime.toString()}');
  }

  /// Clear slab notifications
  Future<void> _clearSlabNotifications() async {
    for (int i = 0; i < _notificationWindow; i++) {
      await _notifications.cancel(_baseNotificationId + i);
    }
  }

  /// Schedule Saturday reminder
  Future<void> scheduleSaturdayReminder() async {
    try {
      final now = DateTime.now();

      if (now.weekday != DateTime.saturday) {
        return;
      }

      await _notifications.cancel(_saturdayReminderNotificationId);

      final reminderTime = DateTime(now.year, now.month, now.day, 20, 0);

      if (reminderTime.isAfter(now)) {
        final canUseExactAlarms = await _ensureExactAlarmPermission(
          promptIfMissing: false,
        );

        await _scheduleNotification(
          id: _saturdayReminderNotificationId,
          title: '📊 Weekly Growth Check',
          body: 'Review your productivity growth this week!',
          scheduledTime: reminderTime,
          payload: 'SATURDAY_REMINDER',
          useExactAlarm: canUseExactAlarms,
        );
      }
    } catch (e) {
      print('❌ Error scheduling Saturday reminder: $e');
    }
  }

  /// Get pending count
  Future<int> getPendingNotificationCount() async {
    final pending = await _notifications.pendingNotificationRequests();
    return pending.length;
  }

  /// Test notification
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Test notification channel',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      9999,
      'Test Notification',
      'This is a test notification',
      notificationDetails,
    );
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
