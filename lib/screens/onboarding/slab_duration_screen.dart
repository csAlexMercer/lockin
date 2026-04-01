import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/constants.dart';

class SlabDurationScreen extends ConsumerStatefulWidget {
  final Function(int) onNext;

  const SlabDurationScreen({super.key, required this.onNext});

  @override
  ConsumerState<SlabDurationScreen> createState() => _SlabDurationScreenState();
}

class _SlabDurationScreenState extends ConsumerState<SlabDurationScreen> {
  int _selectedDuration = AppConstants.defaultSlabDuration;

  void _continue() {
    widget.onNext(_selectedDuration);
  }

  @override
  Widget build(BuildContext context) {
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
                  const Icon(Icons.timer, size: 80, color: Colors.white),
                  const SizedBox(height: 32),
                  Text(
                    'Choose Slab Duration',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'How long should each time slab be?',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$_selectedDuration',
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        const Text(
                          'minutes',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Slider(
                    value: _selectedDuration.toDouble(),
                    min: AppConstants.slabDurations.first.toDouble(),
                    max: AppConstants.slabDurations.last.toDouble(),
                    divisions: AppConstants.slabDurations.length - 1,
                    label: '$_selectedDuration min',
                    activeColor: AppColors.primaryColor,
                    onChanged: (value) {
                      setState(() {
                        _selectedDuration = value.round();
                        // Snap to nearest valid duration
                        _selectedDuration = AppConstants.slabDurations.reduce(
                          (a, b) =>
                              (a - _selectedDuration).abs() <
                                  (b - _selectedDuration).abs()
                              ? a
                              : b,
                        );
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppConstants.slabDurations.first} min',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        '${AppConstants.slabDurations.last} min',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'You can change this later in settings',
                            style: TextStyle(
                              color: Colors.blue.shade900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _continue,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppColors.primaryColor.withAlpha(80),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
