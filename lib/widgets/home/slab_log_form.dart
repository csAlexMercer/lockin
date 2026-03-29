import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/user_settings_provider.dart';
import '../../providers/slab_provider.dart';
import '../../utils/constants.dart';
import '../../utils/time_utils.dart';
import 'productivity_scale_selector.dart';

class SlabLogForm extends ConsumerStatefulWidget {
  const SlabLogForm({super.key});

  @override
  ConsumerState<SlabLogForm> createState() => _SlabLogFormState();
}

class _SlabLogFormState extends ConsumerState<SlabLogForm>
    with WidgetsBindingObserver {
  final TextEditingController _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int? _selectedSlabNumber;
  int _productivityScore = 5;
  bool _isSubmitting = false;
  Timer? _unloggedSlabsRefreshTimer;
  DateTime? _lastRefreshMinute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startUnloggedSlabsAutoRefresh();
  }

  DateTime _currentMinuteStamp() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  void _startUnloggedSlabsAutoRefresh() {
    _lastRefreshMinute = _currentMinuteStamp();

    // Refresh once per minute while this screen is active so newly elapsed
    // slabs appear without manual interaction.
    _unloggedSlabsRefreshTimer = Timer.periodic(const Duration(seconds: 15), (
      _,
    ) {
      if (!mounted) return;

      final currentMinute = _currentMinuteStamp();
      if (_lastRefreshMinute == currentMinute) return;

      _lastRefreshMinute = currentMinute;
      setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      _lastRefreshMinute = _currentMinuteStamp();
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _unloggedSlabsRefreshTimer?.cancel();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final userSettings = ref.read(userSettingsProvider);
    if (userSettings == null) {
      return;
    }

    if (_selectedSlabNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a slab to log')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final slabNotifier = ref.read(slabProvider(userSettings).notifier);
      await slabNotifier.logSlab(
        slabNumber: _selectedSlabNumber!,
        comment: _commentController.text.trim(),
        productivityScore: _productivityScore,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Slab #$_selectedSlabNumber logged successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _commentController.clear();
        setState(() {
          _selectedSlabNumber = null;
          _productivityScore = 5;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging slab: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        if (mounted) {
          setState(() => _isSubmitting = false);
        }
      }
    }
  }

  Future<List<Map<String, dynamic>>> _loadUnloggedSlabs(
    dynamic userSettings,
  ) async {
    final slabNotifier = ref.read(slabProvider(userSettings).notifier);
    final unloggedSlabNumbers = await slabNotifier.getUnloggedSlabs();

    final now = DateTime.now();
    final wakingDayStart = TimeUtils.getWakingDayStart(
      now,
      userSettings.wakingStartMinutes,
    );

    return unloggedSlabNumbers.map((slabNumber) {
      final slabTimeRange = TimeUtils.getSlabTimeRange(
        slabNumber,
        wakingDayStart,
        userSettings.wakingStartMinutes,
        userSettings.slabDurationMinutes,
      );

      return {
        'slabNumber': slabNumber,
        'startTime': slabTimeRange['start']!,
        'endTime': slabTimeRange['end']!,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final userSettings = ref.watch(userSettingsProvider);
    if (userSettings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    ref.watch(slabProvider(userSettings));

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _loadUnloggedSlabs(userSettings),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final unloggedSlabs = snapshot.data!;
        if (unloggedSlabs.isEmpty) {
          return _buildNoUnloggedSlabs();
        }

        return Container(
          // color: AppColors.backgroundColor,
          child: Stack(
            children: [
              // Positioned.fill(
              //   child: Image.asset(
              //     'assets/home_screen.png',
              //     fit: BoxFit.cover,
              //   ),
              // ),

              /// BACKGROUND CONTENT
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoCard(),
                    const SizedBox(height: 16),
                    _buildUnloggedSlabsList(unloggedSlabs),

                    /// Add padding so last items aren't hidden under overlay
                    if (_selectedSlabNumber != null)
                      const SizedBox(height: 300),
                  ],
                ),
              ),

              /// FLOATING OVERLAY FORM
              if (_selectedSlabNumber != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: _buildFloatingForm(unloggedSlabs),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingForm(List<Map<String, dynamic>> unloggedSlabs) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: AppColors.primaryColor.withAlpha(80),
          elevation: 12,
          borderRadius: BorderRadius.circular(16),
          child: Card(
            color: Colors.transparent,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        /// Drag indicator
                        // Container(
                        //   width: 40,
                        //   height: 4,
                        //   margin: const EdgeInsets.only(bottom: 12),
                        //   decoration: BoxDecoration(
                        //     color: Colors.grey.shade400,
                        //     borderRadius: BorderRadius.circular(2),
                        //   ),
                        // ),
                        _buildSelectedSlabCard(unloggedSlabs),

                        const SizedBox(height: 2),

                        _buildCommentField(),

                        const SizedBox(height: 4),

                        ProductivityScaleSelector(
                          value: _productivityScore,
                          onChanged: (value) {
                            setState(() => _productivityScore = value);
                          },
                        ),

                        const SizedBox(height: 20),

                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      setState(() {
                        _selectedSlabNumber = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: AppColors.backgroundColor.withAlpha(120),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Select a slab below to log your activity',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnloggedSlabsList(List<Map<String, dynamic>> unloggedSlabs) {
    return Card(
      color: AppColors.backgroundColor.withAlpha(200),

      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              // color: AppColors.backgroundColor.withAlpha(20),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
            child: Text(
              'Unlogged Slabs (${unloggedSlabs.length})',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: unloggedSlabs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final slab = unloggedSlabs[index];
              final slabNumber = slab['slabNumber'] as int;
              final startTime = slab['startTime'] as DateTime;
              final endTime = slab['endTime'] as DateTime;
              final isSelected = _selectedSlabNumber == slabNumber;

              return ListTile(
                selected: isSelected,
                selectedTileColor: AppColors.primaryColor.withOpacity(0.1),
                leading: CircleAvatar(
                  backgroundColor: isSelected
                      ? AppColors.primaryColor
                      : AppColors.primaryColor.withOpacity(0.2),
                  foregroundColor: isSelected
                      ? Colors.white
                      : AppColors.primaryColor,
                  child: Text(
                    '#$slabNumber',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text(
                  'Slab $slabNumber',
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  '${DateFormat.jm().format(startTime)} - ${DateFormat.jm().format(endTime)}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_circle,
                        color: AppColors.primaryColor,
                      )
                    : const Icon(Icons.circle_outlined),
                onTap: () {
                  setState(() {
                    _selectedSlabNumber = slabNumber;
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedSlabCard(List<Map<String, dynamic>> unloggedSlabs) {
    final selectedSlab = unloggedSlabs.firstWhere(
      (s) => s['slabNumber'] == _selectedSlabNumber,
    );
    final startTime = selectedSlab['startTime'] as DateTime;
    final endTime = selectedSlab['endTime'] as DateTime;

    return Card(
      elevation: 0,
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Logging Slab',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Slab #$_selectedSlabNumber',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${DateFormat.jm().format(startTime)} - ${DateFormat.jm().format(endTime)}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentField() {
    return Card(
      // elevation: 2,
      color: Colors.white.withAlpha(150),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activity Comment',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: 'What did you do during this slab?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_note),
              ),
              maxLines: 3,
              maxLength: 500,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  value = 'No Comment was addded';
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitReview,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.grey,
      ),
      child: _isSubmitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Text(
              'Submit Review',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  Widget _buildNoUnloggedSlabs() {
    return Container(
      color: Colors.transparent,
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, size: 100, color: Colors.green),
              // Padding(
              //   padding: EdgeInsets.all(8.0),
              //   child: Image.asset(
              //     'assets/all_caught_up.png',
              //     width: 150,
              //     height: 150,
              //   ),
              // ),
              SizedBox(height: 16),
              Text(
                'All Caught Up!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'You\'ve logged all your slabs for today',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
