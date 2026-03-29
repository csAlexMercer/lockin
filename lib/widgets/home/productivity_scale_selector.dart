import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../utils/color_utils.dart';

class ProductivityScaleSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const ProductivityScaleSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Card(
      // elevation: 2,
      color: AppColors.textPrimary.withAlpha(150),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Productivity Score',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(20),
              // decoration: BoxDecoration(
              //   // color: ColorUtils.getProductivityColor(value).withAlpha(20),
              //   borderRadius: BorderRadius.circular(12),
              //   // border: Border.all(
              //   //   color: ColorUtils.getProductivityColor(value),
              //   //   width: 2,
              //   // ),
              // ),
              child: Column(
                children: [
                  // Text(
                  //   value >= 0 ? '+$value' : '$value',
                  //   style: TextStyle(
                  //     fontSize: 48,
                  //     fontWeight: FontWeight.bold,
                  //     color: ColorUtils.getProductivityColor(value),
                  //   ),
                  // ),
                  Text(
                    _getScoreLabel(value),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: ColorUtils.getProductivityColor(value),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Slider(
              value: value.toDouble(),
              min: AppConstants.minProductivityScore.toDouble(),
              max: AppConstants.maxProductivityScore.toDouble(),
              divisions:
                  AppConstants.maxProductivityScore -
                  AppConstants.minProductivityScore,
              label: value >= 0 ? '+$value' : '$value',
              activeColor: ColorUtils.getProductivityColor(value),
              inactiveColor: Colors.grey.shade300,
              onChanged: (newValue) => onChanged(newValue.round()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildScaleLabel('-5', AppColors.negativeExtreme),
                  
                  _buildScaleLabel('+5', AppColors.positiveExtreme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScaleLabel(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _getScoreLabel(int score) {
    if (score == -5) return 'Come on! You are better than this';
    if (score == -4) return 'Very Unproductive';
    if (score == -3 || score == -2) return 'Unproductive';
    if (score == -1) return 'Slightly Unproductive';
    if (score == 0) return 'Neutral';
    if (score == 1) return 'Slightly Productive';
    if (score == 2 || score == 3) return 'Productive';
    if (score == 4) return 'Highly Productive';
    return 'Woah! You rocked!';
  }
}
