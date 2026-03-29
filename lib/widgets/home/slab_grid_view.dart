import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lockedin/models/slab_review.dart';
import 'package:lockedin/providers/slab_provider.dart';
import 'package:lockedin/providers/user_settings_provider.dart';
import 'package:lockedin/utils/color_utils.dart';
import 'package:lockedin/utils/constants.dart';
import 'package:lockedin/utils/time_utils.dart';
import 'slab_detail_modal.dart';
import 'daily_review_card.dart';
import '../../utils/review_calculator.dart';

class SlabGridView extends ConsumerStatefulWidget {
  const SlabGridView({super.key});

  @override
  ConsumerState<SlabGridView> createState() => _SlabGridViewState();
}

class _SlabGridViewState extends ConsumerState<SlabGridView> {
  bool _showingToday = true;

  @override
  Widget build(BuildContext context) {
    final userSettings = ref.watch(userSettingsProvider);
    if (userSettings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final slabs = ref.watch(slabProvider(userSettings));

    return FutureBuilder<Map<int, SlabReview?>>(
      future: _loadSlabsForCurrentView(userSettings),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final allSlabs = snapshot.data!;
        return _buildSlabGrid(
          allSlabs: allSlabs,
          userSettings: userSettings,
          isToday: _showingToday,
        );
      },
    );
  }

  Future<Map<int, SlabReview?>> _loadSlabsForCurrentView(
    dynamic userSettings,
  ) async {
    final now = DateTime.now();

    // Get the waking day start (not midnight!)
    final wakingDayStart = _showingToday
        ? TimeUtils.getWakingDayStart(now, userSettings.wakingStartMinutes)
        : TimeUtils.getWakingDayStart(
            now,
            userSettings.wakingStartMinutes,
          ).subtract(const Duration(days: 1));

    return await ref
        .read(slabProvider(userSettings).notifier)
        .getAllSlabsForDate(wakingDayStart);
  }

  Widget _buildDateButton({
    required String label,
    required DateTime date,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd').format(date),
              style: TextStyle(
                color: isSelected ? Colors.white30 : AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector({
    required bool isToday,
    required int wakingStartMinutes,
  }) {
    final now = DateTime.now();
    final todayWakingDayStart = TimeUtils.getWakingDayStart(
      now,
      wakingStartMinutes,
    );
    final yesterdayWakingDayStart = todayWakingDayStart.subtract(
      const Duration(days: 1),
    );

    return Container(
      // color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _buildDateButton(
              label: 'Yesterday',
              date: yesterdayWakingDayStart,
              isSelected: !_showingToday,
              onTap: () => setState(() => _showingToday = false),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDateButton(
              label: 'Today',
              date: todayWakingDayStart,
              isSelected: isToday,
              onTap: () => setState(() => _showingToday = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlabGrid({
    required Map<int, SlabReview?> allSlabs,
    required dynamic userSettings,
    required bool isToday,
  }) {
    final now = DateTime.now();
    final wakingDayStart = isToday
        ? TimeUtils.getWakingDayStart(now, userSettings.wakingStartMinutes)
        : TimeUtils.getWakingDayStart(
            now,
            userSettings.wakingStartMinutes,
          ).subtract(const Duration(days: 1));

    final totalSlabs = TimeUtils.getTotalSlabsInDay(
      userSettings.wakingStartMinutes,
      userSettings.wakingEndMinutes,
      userSettings.slabDurationMinutes,
    );

    final currentSlabNumber = isToday
        ? TimeUtils.getCurrentSlabNumber(
            now,
            userSettings.wakingStartMinutes,
            userSettings.wakingEndMinutes,
            userSettings.slabDurationMinutes,
          )
        : totalSlabs; // Yesterday: all slabs have passed

    // Calculate review
    final loggedSlabs = allSlabs.values.whereType<SlabReview>().toList();
    final review = ReviewCalculator.calculateDailyReview(
      loggedSlabs: loggedSlabs,
      totalSlabsInDay: totalSlabs,
      currentSlabNumber: currentSlabNumber,
    );

    final crossAxisCount = _calculateCrossAxisCount(context);

    return Column(
      children: [
        _buildDateSelector(
          isToday: isToday,
          wakingStartMinutes: userSettings.wakingStartMinutes,
        ),
        // _buildGridHeader(allSlabs, totalSlabs, isToday),
        Expanded(
          child: allSlabs.isEmpty
              ? _buildEmptyState()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1,
                              ),
                          itemCount: totalSlabs,
                          itemBuilder: (context, index) {
                            final slabNumber = index + 1;
                            final slabReview = allSlabs[slabNumber];
                            final isPast = slabNumber <= currentSlabNumber;

                            return _buildSlabCell(
                              slabNumber: slabNumber,
                              slabReview: slabReview,
                              isPast: isPast,
                              userSettings: userSettings,
                              wakingDayStart: wakingDayStart,
                            );
                          },
                        ),
                      ),
                      DailyReviewCard(review: review, isToday: isToday),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildSlabCell({
    required int slabNumber,
    required SlabReview? slabReview,
    required bool isPast,
    required dynamic userSettings,
    required DateTime wakingDayStart,
  }) {
    final slabTimes = TimeUtils.getSlabTimeRange(
      slabNumber,
      wakingDayStart,
      userSettings.wakingStartMinutes,
      userSettings.slabDurationMinutes,
    );
    final isLogged = slabReview != null;
    final color = isLogged
        ? ColorUtils.getProductivityColor(slabReview.productivityScore)
        : (isPast ? Colors.grey.shade300 : Colors.grey.shade100);

    return GestureDetector(
      onTap: isLogged ? () => _showSlabDetail(slabReview, slabTimes) : null,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isLogged ? color.withAlpha(50) : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: isLogged ? [BoxShadow(color: color.withAlpha(30))] : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('#$slabNumber'),
                  // if (isLogged) ...[
                  //   const SizedBox(height: 4),
                  //   Text(
                  //     slabReview.productivityScore >= 0
                  //         ? '+${slabReview.productivityScore}'
                  //         : '${slabReview.productivityScore}',
                  //   ),
                  // ],
                ],
              ),
            ),
            if (!isLogged && isPast)
              Positioned(
                top: 4,
                right: 4,
                child: Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.grey.shade500,
                ),
              ),
            if (isLogged)
              Positioned(
                bottom: 4,
                right: 4,
                child: Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Colors.white.withAlpha(80),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grid_off, size: 80, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'No slabs to display',
              style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Start logging your pslabs to see them here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _showSlabDetail(SlabReview slabReview, Map<String, DateTime> slabTimes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SlabDetailModal(
        slabReview: slabReview,
        slabStartTime: slabTimes['start']!,
        slabEndTime: slabTimes['end']!,
      ),
    );
  }

  int _calculateCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 12;
    if (width > 900) return 10;
    if (width > 600) return 8;
    return 6;
  }
}
