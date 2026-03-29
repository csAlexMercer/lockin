import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../utils/time_utils.dart';

class WakingHoursScreen extends StatefulWidget {
  final Function(int, int) onNext;

  const WakingHoursScreen({super.key, required this.onNext});

  @override
  State<WakingHoursScreen> createState() => _WakingHoursScreenState();
}

class _WakingHoursScreenState extends State<WakingHoursScreen> {
  TimeOfDay _startTime = TimeUtils.minutesToTimeOfDay(
    AppConstants.defaultWakingStart,
  );
  TimeOfDay _endTime = TimeUtils.minutesToTimeOfDay(
    AppConstants.defaultWakingEnd,
  );

  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  void _continue() {
    final startMinutes = TimeUtils.timeOfDayToMinutes(_startTime);
    final endMinutes = TimeUtils.timeOfDayToMinutes(_endTime);

    // Validate that end time is after start time (or overnight)
    if (startMinutes == endMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Start and end time cannot be the same')),
      );
      return;
    }

    widget.onNext(startMinutes, endMinutes);
  }

  String _getDuration() {
    final startMinutes = TimeUtils.timeOfDayToMinutes(_startTime);
    final endMinutes = TimeUtils.timeOfDayToMinutes(_endTime);

    int duration = endMinutes - startMinutes;
    if (duration < 0) duration += 1440; // Handle overnight

    final hours = duration ~/ 60;
    final minutes = duration % 60;

    if (minutes == 0) {
      return '$hours hours';
    }
    return '$hours hours $minutes minutes';
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/onboarding_background.png',
              fit: BoxFit.fill,
            ),
          ),
          SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.access_time,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 32),
                Text(
                  'Set Your Waking Hours',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Select the time range you\'re typically awake',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                _buildTimeSelector(
                  label: 'Start Time',
                  time: _startTime,
                  onTap: _selectStartTime,
                  icon: Icons.wb_sunny,
                ),
                const SizedBox(height: 24),
                _buildTimeSelector(
                  label: 'End Time',
                  time: _endTime,
                  onTap: _selectEndTime,
                  icon: Icons.nightlight_round,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withAlpha(10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timelapse, color: AppColors.primaryColor,),
                        const SizedBox(width: 8,),
                        Text(
                          'Duration: ${_getDuration()}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32,),
                ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primaryColor.withAlpha(90),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),]
      ),
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primaryColor),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryColor, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TimeUtils.formatTimeOfDay(time),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppColors.primaryColor),
          ],
        ),
      ),
    );
  }
}
