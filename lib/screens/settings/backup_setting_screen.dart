import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_settings.dart';
import '../../services/app_user_service.dart';
import '../../services/registry_service.dart';
import '../../services/email_verification_service.dart';
import '../../services/backup_service.dart';
import '../../services/enable_backup_service.dart';
import '../../services/backup_scheduler_service.dart';
import '../../utils/constants.dart';
import 'package:intl/intl.dart';

class BackupSettingsScreen extends ConsumerStatefulWidget {
  final Isar isar;
  final UserSettings userSettings;

  const BackupSettingsScreen({
    super.key,
    required this.isar,
    required this.userSettings,
  });

  @override
  ConsumerState<BackupSettingsScreen> createState() =>
      _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends ConsumerState<BackupSettingsScreen> {
  late AppUserService _appUserService;
  late RegistryService _registryService;
  late EmailVerificationService _emailVerificationService;
  late BackupService _backupService;
  late EnableBackupService _enableBackupService;

  bool _servicesReady = false;
  bool _isLoading = false;
  Map<String, dynamic>? _backupMetadata;

  static final RegExp _emailRegex = RegExp(
    r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$",
  );

  bool _isValidEmail(String email) {
    final normalized = email.trim();
    if (normalized.isEmpty || normalized.length > 254) {
      return false;
    }
    return _emailRegex.hasMatch(normalized);
  }

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _initializeServices();
    await _loadBackupMetadata();
  }

  Future<void> _initializeServices() async {
    final prefs = await SharedPreferences.getInstance();
    _appUserService = AppUserService(prefs);
    _registryService = RegistryService(_appUserService, prefs);
    _emailVerificationService = EmailVerificationService(
      _registryService,
      _appUserService,
    );
    _backupService = BackupService(_appUserService, _registryService);
    _enableBackupService = EnableBackupService(
      _appUserService,
      _registryService,
      _backupService,
      _emailVerificationService,
    );

    if (!mounted) return;
    setState(() {
      _servicesReady = true;
    });
  }

  Future<void> _loadBackupMetadata() async {
    if (!_servicesReady) return;
    if (_appUserService.backupEnabled) {
      final metadata = await _backupService.getBackupMetadata();
      if (!mounted) return;
      setState(() {
        _backupMetadata = metadata;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_servicesReady) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Backup & Sync'),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final emailStatus = _appUserService.emailStatus;
    final email = _appUserService.email;
    final backupEnabled = _appUserService.backupEnabled;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Sync'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Email Status Card
          _buildEmailStatusCard(emailStatus, email),
          const SizedBox(height: 16),

          // Backup Status Card
          if (emailStatus == 'verifiedAndLinked')
            _buildBackupStatusCard(backupEnabled),

          // Backup Information (if enabled)
          if (backupEnabled && _backupMetadata != null) ...[
            const SizedBox(height: 16),
            _buildBackupInfoCard(),
          ],

          // Actions
          const SizedBox(height: 16),
          _buildActionButtons(emailStatus, email, backupEnabled),
        ],
      ),
    );
  }

  Widget _buildEmailStatusCard(String? emailStatus, String? email) {
    IconData icon;
    Color color;
    String title;
    String subtitle;

    switch (emailStatus) {
      case 'notProvided':
        icon = Icons.email_outlined;
        color = Colors.grey;
        title = 'No Email Provided';
        subtitle = 'Add an email to enable backup';
        break;
      case 'providedUnverified':
        icon = Icons.mark_email_unread;
        color = Colors.orange;
        title = 'Email Not Verified';
        subtitle = email ?? 'Verify your email to enable backup';
        break;
      case 'verifiedAndLinked':
        icon = Icons.verified;
        color = Colors.green;
        title = 'Email Verified';
        subtitle = email ?? 'Email verified successfully';
        break;
      default:
        icon = Icons.error;
        color = Colors.red;
        title = 'Unknown Status';
        subtitle = 'Please contact support';
    }

    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget _buildBackupStatusCard(bool backupEnabled) {
    return Card(
      color: backupEnabled ? Colors.green.shade50 : Colors.grey.shade50,
      child: SwitchListTile(
        secondary: Icon(
          backupEnabled ? Icons.cloud_done : Icons.cloud_off,
          color: backupEnabled ? Colors.green : Colors.grey,
        ),
        title: const Text(
          'Cloud Backup',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          backupEnabled
              ? 'Your data is backed up weekly'
              : 'Enable to backup your data',
        ),
        value: backupEnabled,
        onChanged: _isLoading ? null : (value) => _toggleBackup(value),
      ),
    );
  }

  Widget _buildBackupInfoCard() {
    final backups = List<Map<String, dynamic>>.from(
      _backupMetadata?['backups'] ?? [],
    );

    if (backups.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No backups yet'),
        ),
      );
    }

    final latestBackup = backups.first;
    final timestamp = (latestBackup['timestamp'] as Timestamp?)?.toDate();
    final slabCount = latestBackup['slabCount'] as int? ?? 0;
    final size = latestBackup['size'] as int? ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Latest Backup',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.access_time,
              'Last backup',
              timestamp != null
                  ? DateFormat('MMM dd, yyyy • hh:mm a').format(timestamp)
                  : 'Never',
            ),
            _buildInfoRow(
              Icons.assessment,
              'Slab reviews',
              '$slabCount reviews',
            ),
            _buildInfoRow(
              Icons.storage,
              'Backup size',
              '${(size / 1024).toStringAsFixed(1)} KB',
            ),
            _buildInfoRow(
              Icons.backup,
              'Total backups',
              '${backups.length} backup${backups.length > 1 ? 's' : ''}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    String? emailStatus,
    String? email,
    bool backupEnabled,
  ) {
    return Column(
      children: [
        // Verify Email Button (if not verified)
        if (emailStatus == 'providedUnverified' && email != null)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : () => _verifyEmail(email),
              icon: const Icon(Icons.verified_user),
              label: const Text('Verify Email'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ),

        // Add/Change Email Button
        if (emailStatus != 'verifiedAndLinked')
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _addOrChangeEmail,
              icon: Icon(emailStatus == 'notProvided' ? Icons.add : Icons.edit),
              label: Text(
                emailStatus == 'notProvided' ? 'Add Email' : 'Change Email',
              ),
            ),
          ),

        // Manual Backup Button (if backup enabled)
        if (backupEnabled) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _manualBackup,
              icon: const Icon(Icons.backup),
              label: const Text('Backup Now'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _verifyEmail(String email) async {
    setState(() => _isLoading = true);

    try {
      await _emailVerificationService.sendVerificationLink(email);

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Verification Link Sent'),
            content: Text(
              'A verification link has been sent to $email. '
              'Please click the link in your email to verify your account.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addOrChangeEmail() async {
    final emailController = TextEditingController(
      text: _appUserService.email ?? '',
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        String? validationMessage;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final trimmedEmail = emailController.text.trim();
            final canSave = _isValidEmail(trimmedEmail);

            return AlertDialog(
              title: Text(
                _appUserService.email == null ? 'Add Email' : 'Change Email',
              ),
              content: TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (validationMessage != null) {
                    setDialogState(() {
                      validationMessage = null;
                    });
                  } else {
                    setDialogState(() {});
                  }
                },
                onSubmitted: (_) {
                  if (canSave) {
                    Navigator.pop(context, trimmedEmail);
                  } else {
                    setDialogState(() {
                      validationMessage = 'Enter a valid email address';
                    });
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'your@email.com',
                  errorText: validationMessage,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: canSave
                      ? () => Navigator.pop(context, trimmedEmail)
                      : () {
                          setDialogState(() {
                            validationMessage = 'Enter a valid email address';
                          });
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() => _isLoading = true);

      try {
        await _emailVerificationService.changeEmail(result);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Email updated to $result. Please verify it.'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() {});
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }

    emailController.dispose();
  }

  Future<void> _toggleBackup(bool enable) async {
    setState(() => _isLoading = true);

    try {
      if (enable) {
        // Enable backup
        await _enableBackupService.enableBackup(widget.isar);

        // Schedule weekly backups
        await BackupSchedulerService.scheduleWeeklyBackup();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backup enabled! First backup created.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Disable backup
        await _enableBackupService.disableBackup();

        // Cancel weekly backups
        await BackupSchedulerService.cancelWeeklyBackup();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backup disabled'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      setState(() {});
      await _loadBackupMetadata();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _manualBackup() async {
    setState(() => _isLoading = true);

    try {
      await _backupService.createBackup(widget.isar);

      await _loadBackupMetadata();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
