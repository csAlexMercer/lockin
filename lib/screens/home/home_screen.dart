import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lockedin/widgets/home/slab_grid_view.dart';
import '../../providers/user_settings_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/slab_provider.dart';
import '../../utils/constants.dart';
import '../../utils/time_utils.dart';
import '../../widgets/home/slab_log_form.dart';
import '../growth/my_growth_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final userSettings = ref.watch(userSettingsProvider);

    if (userSettings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      // Remove default background color to let Stack background show through
      backgroundColor: Colors.transparent,
      
      // Prevent resize when keyboard appears
      resizeToAvoidBottomInset: false,
      
      body: Stack(
        children: [
          // Background Image Layer (Fixed, doesn't scroll)
          Positioned.fill(
            child: Image.asset(
              'assets/home_screen.png', // Your image path
              fit: BoxFit.cover, // Covers entire screen
              
              colorBlendMode: BlendMode.darken,
            ),
          ),
          
          // Main Content Layer (Scrollable)
          Column(
            children: [
              // AppBar
              AppBar(
                title: Text('Hello, ${userSettings.name}!'),
                backgroundColor: AppColors.primaryColor.withAlpha(10), // More transparent
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              
              // Tab Bar
              _buildTabBar(),
              
              // Content Area
              Expanded(
                child: _currentTabIndex == 0
                    ? _buildLogSlabTab()
                    : _buildViewSlabsTab(),
              ),
            ],
          ),
        ],
      ),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.primaryColor,
        backgroundColor: Colors.white, // Slightly transparent
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'My Growth',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            final userSettings = ref.read(userSettingsProvider);
            final isar = ref.read(isarProvider);
            isar.when(
              data: (isar_data) {
                if (userSettings != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MyGrowthScreen(
                        isar: isar_data,
                        userSettings: userSettings,
                      ),
                    ),
                  );
                }
              },
              error: (error, stackTrace) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error loading growth data: $error')),
                );
              },
              loading: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Loading growth data...')),
                );
              },
            );
          } else if (index == 2) {
            final userSettings = ref.read(userSettingsProvider);
            final isar = ref.read(isarProvider);
            isar.when(
              data: (isar_data) {
                if (userSettings != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        isar: isar_data,
                        userSettings: userSettings,
                      ),
                    ),
                  );
                }
              },
              error: (error, stackTrace) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error loading settings: $error')),
                );
              },
              loading: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Loading settings...')),
                );
              },
            );
          }
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.primaryColor.withAlpha(10), // More transparent
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _currentTabIndex = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: _currentTabIndex == 0
                    ? const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(width: 3, color: Colors.white),
                        ),
                      )
                    : const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 3,
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                child: Text(
                  'Log Slab',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: _currentTabIndex == 0 ? FontWeight.bold : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _currentTabIndex = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: _currentTabIndex == 1
                    ? const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(width: 3, color: Colors.white),
                        ),
                      )
                    : const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 3,
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                child: Text(
                  'View Slabs',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: _currentTabIndex == 1 ? FontWeight.bold : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogSlabTab() {
    return const SlabLogForm();
  }

  Widget _buildViewSlabsTab() {
    return const SlabGridView();
  }
}