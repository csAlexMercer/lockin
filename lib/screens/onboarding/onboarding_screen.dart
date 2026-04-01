import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lockedin/models/user_settings.dart';
import 'package:lockedin/providers/user_settings_provider.dart';
import 'package:lockedin/services/app_user_service.dart';
import 'package:lockedin/services/registry_service.dart';
import 'package:lockedin/screens/onboarding/email_input_screen.dart';
import 'package:lockedin/screens/onboarding/name_input_screen.dart';
import 'package:lockedin/screens/onboarding/slab_duration_screen.dart';
import 'package:lockedin/screens/onboarding/waking_hours_screen.dart';
import 'package:lockedin/utils/constants.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isCompleting = false;

  String? _name;
  int? _wakingStartMinutes;
  int? _wakingEndMinutes;
  int? _slabDurationMinutes;
  String? _email;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage++;
      });
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    if (_name == null ||
        _wakingStartMinutes == null ||
        _wakingEndMinutes == null ||
        _slabDurationMinutes == null ||
        _isCompleting) {
      return;
    }

    setState(() {
      _isCompleting = true;
    });

    final settings = UserSettings()
      ..name = _name!
      ..wakingStartMinutes = _wakingStartMinutes!
      ..wakingEndMinutes = _wakingEndMinutes!
      ..slabDurationMinutes = _slabDurationMinutes!
      ..notificationFrequency = AppConstants.defaultNotificationFrequency
      ..backupEnabled = false
      ..lastBackupTime = null
      ..cloudEmail = _email
      ..onboardingCompletedAt = DateTime.now();

    try {
      await ref.read(userSettingsProvider.notifier).saveSettings(settings);

      final prefs = await SharedPreferences.getInstance();
      final appUserService = AppUserService(prefs);
      final registryService = RegistryService(appUserService, prefs);

      registryService
          .createRegistryAfterOnboarding(name: _name!, email: _email)
          .catchError((e) {
            print('Registry creation queued due to: $e');
          });
    } finally {
      if (mounted) {
        setState(() {
          _isCompleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              NameInputScreen(
                onNext: (name) {
                  _name = name;
                  _nextPage();
                },
              ),
              WakingHoursScreen(
                onNext: (startMinutes, endMinutes) {
                  _wakingStartMinutes = startMinutes;
                  _wakingEndMinutes = endMinutes;
                  _nextPage();
                },
              ),
              SlabDurationScreen(
                onNext: (durationMinutes) {
                  _slabDurationMinutes = durationMinutes;
                  _nextPage();
                },
              ),
              EmailInputScreen(
                userName: _name ?? 'there',
                onComplete: (email) {
                  _email = email;
                  _nextPage();
                },
              ),
            ],
          ),
          if (_isCompleting)
            const ColoredBox(
              color: Color(0x66000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
