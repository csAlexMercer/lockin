import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lockedin/services/app_user_service.dart';
import 'package:lockedin/services/registry_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/user_settings_provider.dart';
import 'utils/constants.dart';
import 'providers/database_provider.dart';
import 'providers/slab_provider.dart';
import 'providers/growth_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'models/user_settings.dart';
import 'services/notification_service.dart';

final startupFlowProvider = FutureProvider<UserSettings?>((ref) async {
  await ref.watch(isarProvider.future);
  await ref.watch(userSettingsInitializationProvider.future);

  final settings = ref.watch(userSettingsProvider);
  if (settings == null) {
    return null;
  }

  await Future.wait([
    ref.watch(slabInitializationProvider.future),
    ref.watch(growthInitializationProvider.future),
  ]);

  return settings;
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryColor,
        scaffoldBackgroundColor: AppColors.backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AppInitializer(),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _didScheduleNotifications = false;

  @override
  void initState() {
    super.initState();
    _processPendingRegistry();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final startupSettingsAsync = ref.watch(startupFlowProvider);
        return startupSettingsAsync.when(
          data: (startupSettings) {
            if (startupSettings == null) {
              return const OnboardingScreen();
            }

            if (!_didScheduleNotifications) {
              _didScheduleNotifications = true;
              _scheduleNotifications(startupSettings);
            }
            return const HomeScreen();
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, stack) => Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error initializing app: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(startupFlowProvider);
                      ref.invalidate(isarProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _scheduleNotifications(UserSettings settings) async {
    final notificationService = NotificationService();
    final hasPermission = await notificationService.requestPermissions();
    if (!hasPermission) {
      print('Notification permission denied');
      return;
    }
    await notificationService.scheduleNotifications(settings);
    await notificationService.scheduleSaturdayReminder();
  }

  Future<void> _processPendingRegistry() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final appUserService = AppUserService(prefs);
      final registryService = RegistryService(appUserService, prefs);

      await registryService.processPendingRegistry();
    } catch (e) {
      print('Error processing pending registry: $e');
    }
  }
}
