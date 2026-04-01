import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../models/user_settings.dart';
import '../../providers/user_settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/time_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../services/notification_service.dart';
import 'backup_setting_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  final Isar isar;
  final UserSettings userSettings;

  const SettingsScreen({
    super.key,
    required this.isar,
    required this.userSettings,
  });

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  PackageInfo? _packageInfo;
  int _aboutTapCount = 0;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildSectionHeader('Personal Information'),
          _buildNameTile(context),
          const Divider(height: 1),

          _buildSectionHeader('Tracking Configuration'),
          _buildWakingHoursTile(),
          const Divider(height: 1),
          _buildSlabDurationTile(),
          const Divider(height: 1),

          _buildSectionHeader('Notifications'),
          _buildNotificationTile(),
          const Divider(height: 1),

          _buildSectionHeader('Email and Cloud Backup'),
          _buildBackupTile(),
          const Divider(height: 1),

          _buildSectionHeader('About'),
          _buildAboutTile(),
          _showAbout(),
          _buildVersionTile(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }

  Widget _buildNameTile(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.person, color: AppColors.primaryColor),
      title: const Text('Name'),
      subtitle: Text(widget.userSettings.name),
      trailing: const Icon(Icons.edit, color: AppColors.primaryColor, size: 20),
      onTap: () => _editName(context),
    );
  }

  Widget _buildWakingHoursTile() {
    return ListTile(
      leading: const Icon(Icons.access_time, color: AppColors.primaryColor),
      title: const Text('Waking Hours'),
      subtitle: Text(
        '${widget.userSettings.wakingStartTime}:00 - ${widget.userSettings.wakingEndTime}:00',
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.primaryColor,
        size: 20,
      ),
      onTap: _editWakingHours,
    );
  }

  Widget _buildSlabDurationTile() {
    return ListTile(
      leading: const Icon(Icons.timer, color: AppColors.primaryColor),
      title: const Text('Slab Duration'),
      subtitle: Text('${widget.userSettings.slabDurationMinutes} minutes'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _editSlabDuration,
    );
  }

  Widget _buildNotificationTile() {
    final frequency = _getNotificationFrequencyText(
      widget.userSettings.notificationFrequency,
    );
    return ListTile(
      leading: const Icon(Icons.notifications, color: AppColors.primaryColor),
      title: const Text('Notifications Frequency'),
      subtitle: Text(frequency),
      trailing: const Icon(Icons.chevron_right),
      onTap: _editNotifications,
    );
  }

  Widget _buildBackupTile() {
    return ListTile(
      leading: const Icon(Icons.cloud_upload, color: AppColors.primaryColor),
      title: const Text('Backup & Sync'),
      subtitle: const Text('Manage email and cloud backups'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BackupSettingsScreen(
              isar: widget.isar,
              userSettings: widget.userSettings,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAboutTile() {
    return ListTile(
      leading: const Icon(Icons.info),
      title: const Text('About ${AppConstants.appName}'),
      onTap: _handleAboutTap,
    );
  }

  void _handleAboutTap() {
    setState(() {
      _aboutTapCount++;
    });

    if (_aboutTapCount >= 5) {
      _aboutTapCount = 0;
      _showSecretCard();
    }
  }

  Widget _buildVersionTile() {
    return ListTile(
      leading: const Icon(Icons.code, color: Colors.grey),
      title: const Text('Version'),
      subtitle: Text(
        _packageInfo != null
            ? 'v${_packageInfo!.version} (${_packageInfo!.buildNumber})'
            : 'Loading...',
      ),
    );
  }

  Future<bool> _showChangeWarning(String settingName) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Important Notice'),
        content: Text(
          'Changing $settingName may affect how your existing slab data is displayed. '
          'This will not delete any data, but slab numbers and times may be recalculated.\n\n'
          'Do you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<void> _editName(BuildContext context) async {
    String? result;

    result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        final TextEditingController controller = TextEditingController(
          text: widget.userSettings.name,
        );
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            // controller.dispose();
          },
          child: AlertDialog(
            title: const Text('Edit Name'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              textCapitalization: TextCapitalization.words,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    Navigator.pop(dialogContext, controller.text.trim());
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );

    if (result != null && result != widget.userSettings.name) {
      await ref.read(userSettingsProvider.notifier).updateName(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name updated successfully')),
        );
        // Refresh the screen to show new name
        setState(() {});
      }
    }
    // controller.dispose();
  }

  Future<void> _editWakingHours() async {
    final confirmed = await _showChangeWarning('waking hours');
    if (!confirmed) return;
    TimeOfDay startTime = TimeUtils.minutesToTimeOfDay(
      widget.userSettings.wakingStartMinutes,
    );
    TimeOfDay endTime = TimeUtils.minutesToTimeOfDay(
      widget.userSettings.wakingEndMinutes,
    );

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Waking Hours'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.wb_sunny),
                title: const Text('Start Time'),
                subtitle: Text(TimeUtils.formatTimeOfDay(startTime)),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: startTime,
                  );
                  if (picked != null) {
                    setDialogState(() {
                      startTime = picked;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.nightlight_round),
                title: const Text('End Time'),
                subtitle: Text(TimeUtils.formatTimeOfDay(endTime)),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: endTime,
                  );
                  if (picked != null) {
                    setDialogState(() {
                      endTime = picked;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final startMinutes = TimeUtils.timeOfDayToMinutes(startTime);
                final endMinutes = TimeUtils.timeOfDayToMinutes(endTime);

                if (startMinutes == endMinutes) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Start and end time cannot be the same'),
                    ),
                  );
                  return;
                }

                await ref
                    .read(userSettingsProvider.notifier)
                    .updateWakingHours(startMinutes, endMinutes);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Waking hours updated successfully'),
                    ),
                  );
                  setState(() {}); // Refresh to show new hours
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final updatedSettings = ref.read(userSettingsProvider);
    if (updatedSettings != null) {
      await NotificationService().scheduleNotifications(updatedSettings);
    }
  }

  Future<void> _editSlabDuration() async {
    final confirmed = await _showChangeWarning('slab duration');
    if (!confirmed) return;
    int selectedDuration = widget.userSettings.slabDurationMinutes;

    final result = await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Slab Duration'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose the duration of each time slab',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primaryColor.withAlpha(60),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      '$selectedDuration',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    const Text('Minutes', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Slider(
                value: selectedDuration.toDouble(),
                min: AppConstants.slabDurations.first.toDouble(),
                max: AppConstants.slabDurations.last.toDouble(),
                divisions: AppConstants.slabDurations.length - 1,
                label: '$selectedDuration min',
                onChanged: (value) {
                  setDialogState(() {
                    selectedDuration = value.round();
                    selectedDuration = AppConstants.slabDurations.reduce(
                      (a, b) =>
                          (a - selectedDuration).abs() <
                              (b - selectedDuration).abs()
                          ? a
                          : b,
                    );
                  });
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${AppConstants.slabDurations.first} min'),
                  Text('${AppConstants.slabDurations.last} min'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(userSettingsProvider.notifier)
                    .updateSlabDuration(selectedDuration);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Slab duration updated successfully'),
                    ),
                  );
                  setState(() {}); // Refresh to show new duration
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final updatedSettings = ref.read(userSettingsProvider);
    if (updatedSettings != null) {
      await NotificationService().scheduleNotifications(updatedSettings);
    }
  }

  Future<void> _editNotifications() async {
    String selectedFrequency = widget.userSettings.notificationFrequency;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Frequency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNotificationOption(
              AppConstants.notifEverySlab,
              'Every Slab',
              'Notification at the end of each slab',
              selectedFrequency,
            ),
            _buildNotificationOption(
              AppConstants.notifHourly,
              'Every Hour',
              'Notification each hour',
              selectedFrequency,
            ),
            _buildNotificationOption(
              AppConstants.notifEvery2Hours,
              'Every 2 Hours',
              'Notification every 2 hours',
              selectedFrequency,
            ),
            _buildNotificationOption(
              AppConstants.notifEndOfDay,
              'End of Day',
              'Notification at the day end',
              selectedFrequency,
            ),
            _buildNotificationOption(
              AppConstants.notifNone,
              'Disabled',
              'Notifications disabled',
              selectedFrequency,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selectedFrequency),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result != widget.userSettings.notificationFrequency) {
      await ref
          .read(userSettingsProvider.notifier)
          .updateNotificationFrequency(result);
      final updatedSettings = ref.read(userSettingsProvider);
      if (updatedSettings != null) {
        await NotificationService().scheduleNotifications(updatedSettings);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Notification frequency updated to ${_getNotificationFrequencyText(result)}',
            ),
          ),
        );
        setState(() {});
      }
    }
  }

  Widget _buildNotificationOption(
    String value,
    String title,
    String subtitle,
    String currentValue,
  ) {
    final isSelected = value == currentValue;

    return RadioListTile<String>(
      value: value,
      groupValue: currentValue,
      onChanged: (newValue) {
        if (newValue != null) {
          Navigator.pop(context, newValue);
        }
      },
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(subtitle),
      activeColor: AppColors.primaryColor,
    );
  }

  String _getNotificationFrequencyText(String frequency) {
    switch (frequency) {
      case AppConstants.notifEverySlab:
        return 'Every slab';
      case AppConstants.notifHourly:
        return 'Every hour';
      case AppConstants.notifEvery2Hours:
        return 'Every 2 hours';
      case AppConstants.notifEndOfDay:
        return 'End of day';
      case AppConstants.notifNone:
        return 'Disabled';
      default:
        return 'Unknown';
    }
  }

  Widget _showAbout() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          const SizedBox(height: 16),
          const Text(
            'LockedIn helps you monitor your day-to-day activity and help in converting into productivity. The app is your productivity companion from the moment you wake up to the last minute of your day. The history and growth tracker helps you monitor your productivity and track your progress as you become the best version of your productive self.',
          ),
          // const SizedBox(height: 16),
          // const Text(
          //   'Features:',
          //   style: TextStyle(fontWeight: FontWeight.bold),
          // ),
          // const Text('• Log productivity for time slabs'),
          // const Text('• View daily and historical data'),
          // const Text('• Track growth over 7 and 30 days'),
          // const Text('• Customizable time tracking'),
          const SizedBox(height: 16),
          const Text(
            'Made with ❤️.',
            style: TextStyle(fontStyle: FontStyle.normal),
          ),
        ],
      ),
    );
  }

  void _showSecretCard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Hey!",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "The development of LockedIn is dedicated to a wonderful person and to whome the credit of the idea of this app goes to. This app is also a token of appreciation for them. This is for you. - Your Friend, with love.",
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
