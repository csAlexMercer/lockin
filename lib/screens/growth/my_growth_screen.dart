import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../models/user_settings.dart';
import 'package:lockedin/providers/growth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/growth/last_7_days_view.dart';
import '../../widgets/growth/last_30_days_view.dart';

class MyGrowthScreen extends ConsumerStatefulWidget {
  final Isar isar;
  final UserSettings userSettings;
  const MyGrowthScreen({super.key, required this.isar, required this.userSettings});

  @override
  ConsumerState<MyGrowthScreen> createState() => _MyGrowthScreenState();
}

class _MyGrowthScreenState extends ConsumerState<MyGrowthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return ProviderScope(
      overrides: [
        growthProvider.overrideWith((ref) => GrowthNotifier(widget.isar, widget.userSettings)),
      ],
      child: Consumer(
        builder: (context, ref, child) {
          final growthData = ref.watch(growthProvider);
          return Scaffold(
            
            appBar: AppBar(
              title: const Text('My Growth'),
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              // actions: [
              //   IconButton(
              //     icon: const Icon(Icons.refresh),
              //     onPressed: () {
              //       ref.read(growthProvider.notifier).refresh();
              //     },
              //     tooltip: 'Refresh',
              //   ),
              // ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                tabs: const [
                  Tab(text: 'Last 7 Days'),
                  Tab(text: 'Last 30 Days'),
                ],
              ),
            ),
            body: growthData.when(
              data: (data) => TabBarView(
                controller: _tabController,
                children: [
                  Last7DaysView(growthData: data),
                  Last30DaysView(growthData: data),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load growth data.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.red[700]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.red[400]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(growthProvider.notifier).refresh();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        
      ),
    );
  }
}
