import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/slab_review.dart';
import '../../utils/constants.dart';
import '../../utils/color_utils.dart';

class SlabDetailModal extends StatelessWidget {
  final SlabReview slabReview;
  final DateTime slabStartTime;
  final DateTime slabEndTime;

  const SlabDetailModal({
    super.key,
    required this.slabReview,
    required this.slabStartTime,
    required this.slabEndTime,
  });

  @override
  Widget build(BuildContext context) {
    final color = ColorUtils.getProductivityColor(slabReview.productivityScore);
    
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDragHandle(),
                _buildHeader(color),
                _buildContent(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDragHandle() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Slab #${slabReview.slabNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.assessment,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            slabReview.productivityScore >= 0 
                ? '+${slabReview.productivityScore}' 
                : '${slabReview.productivityScore}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getScoreLabel(slabReview.productivityScore),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${DateFormat.jm().format(slabStartTime)} - ${DateFormat.jm().format(slabEndTime)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoRow(
            icon: Icons.calendar_today,
            label: 'Date',
            value: DateFormat('EEEE, MMM dd, yyyy').format(slabReview.dateDay),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.schedule,
            label: 'Duration',
            value: _getDuration(),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(
                Icons.comment,
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Activity Comment',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              slabReview.comment.isEmpty 
                  ? 'No comment provided' 
                  : slabReview.comment,
              style: TextStyle(
                fontSize: 16,
                color: slabReview.comment.isEmpty 
                    ? Colors.grey.shade400 
                    : AppColors.primaryColor,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildProductivityScale(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primaryColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductivityScale() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.bar_chart,
              color: AppColors.primaryColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            const Text(
              'Productivity Scale',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.negativeExtreme,
                      AppColors.neutral,
                      AppColors.positiveExtreme,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: _getPositionForScore(slabReview.productivityScore)*360,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('-5', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text('0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text('+5', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  double _getPositionForScore(int score) {
    // Map score from -5 to 5 into 0 to 1 range
    final normalized = (score + 5) / 10.0;
    // Calculate position (considering container width minus indicator width)
    return normalized * (1.0 - 0.02); // 0.02 accounts for indicator width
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

  String _getDuration() {
    final duration = slabEndTime.difference(slabStartTime);
    final minutes = duration.inMinutes;
    
    if (minutes < 60) {
      return '$minutes minutes';
    }
    
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    
    if (remainingMinutes == 0) {
      return '$hours ${hours == 1 ? 'hour' : 'hours'}';
    }
    
    return '$hours ${hours == 1 ? 'hour' : 'hours'} $remainingMinutes minutes';
  }
}