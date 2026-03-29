import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/growth_provider.dart';
import '../../providers/user_settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/color_utils.dart';
import '../../models/user_settings.dart';

class Last7DaysView extends ConsumerWidget {
  final GrowthData growthData;

  const Last7DaysView({super.key, required this.growthData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userSettings = ref.watch(userSettingsProvider);

    if (userSettings == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(

      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/home_screen.png',
            fit: BoxFit.cover,
            colorBlendMode: BlendMode.darken,
          ),
        ),
        Container(
          // color: AppColors.backgroundColor,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              _buildSummaryCard(),
              _buildHourlyGrid(userSettings, ref),
              _buildLineChart(),
              const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ]
    );
  }

  Widget _buildSummaryCard() {
    final totalScore = growthData.last7Days
        .map((d) => d.totalScore)
        .reduce((a, b) => a + b);
    final totalSlabs = growthData.last7Days
        .map((d) => d.totalSlabs)
        .reduce((a, b) => a + b);
    final averageScore = totalSlabs > 0 ? totalScore / totalSlabs : 0.0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor,
            AppColors.primaryColor.withBlue(255),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '7-Day Summary',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(
                'Total Score',
                totalScore.toStringAsFixed(0),
                Icons.assessment,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white30,
              ),
              _buildSummaryItem(
                'Avg Score',
                averageScore.toStringAsFixed(1),
                Icons.trending_up,
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white30,
              ),
              _buildSummaryItem(
                'Total Slabs',
                totalSlabs.toString(),
                Icons.grid_on,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyGrid(UserSettings userSettings, WidgetRef ref) {
    final growthNotifier = ref.read(growthProvider.notifier);
    final wakingHours = growthNotifier.getWakingHours();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(100),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.grid_view, color: AppColors.primaryColor, size: 20),
              SizedBox(width: 8),
              Text(
                'Hourly Productivity Heatmap',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with hours
                Row(
                  children: [
                    const SizedBox(width: 80), // Space for day labels
                    ...wakingHours.map((hour) => Container(
                          width: 40,
                          height: 30,
                          alignment: Alignment.center,
                          margin: const EdgeInsets.all(1),
                          child: Text(
                            '${hour.toString().padLeft(2, '0')}h',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade200,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 4),
                // Grid rows
                ...growthData.last7Days.map((dayData) => _buildDayRow(
                      dayData,
                      wakingHours,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildColorLegend(),
        ],
      ),
    );
  }

  Widget _buildDayRow(DayGrowth dayData, List<int> wakingHours) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          // Day label
          SizedBox(
            width: 80,
            child: Text(
              DateFormat('E, MMM d').format(dayData.date),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          // Hour cells
          ...wakingHours.map((hour) {
            final score = dayData.hourlyScores[hour];
            final color = score != null
                ? ColorUtils.getProductivityColor(score.round())
                : Colors.grey.shade200;

            return Container(
              width: 40,
              height: 36,
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: score != null ? color.withOpacity(0.5) : Colors.grey.shade300,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: score != null
                  ? Text(
                      score >= 0 ? '+${score.toStringAsFixed(0)}' : score.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )
                  : null,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildColorLegend() {
    return Row(
      children: [
        Text(
          'Low',
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 8),
        ...List.generate(11, (index) {
          final score = index - 5;
          return Container(
            width: 24,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: ColorUtils.getProductivityColor(score),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
        const SizedBox(width: 8),
        Text(
          'High',
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildLineChart() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(100),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.show_chart, color: AppColors.primaryColor, size: 20),
              SizedBox(width: 8),
              Text(
                'Daily Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              _buildLineChartData(),
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _buildLineChartData() {
    final spots = <FlSpot>[];
    
    for (int i = 0; i < growthData.last7Days.length; i++) {
      final dayData = growthData.last7Days[i];
      spots.add(FlSpot(i.toDouble(), dayData.totalScore));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 10,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: Colors.grey.shade200,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= growthData.last7Days.length) {
                return const Text('');
              }
              final date = growthData.last7Days[index].date;
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  DateFormat('E').format(date),
                  style: TextStyle(
                    color: Colors.grey.shade200,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
          left: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppColors.primaryColor,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 5,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: AppColors.primaryColor,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: AppColors.primaryColor.withOpacity(0.1),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.toInt();
              final date = growthData.last7Days[index].date;
              return LineTooltipItem(
                '${DateFormat('MMM d').format(date)}\n${spot.y.toStringAsFixed(0)} pts',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}