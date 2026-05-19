import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/extensions.dart';
import '../../providers/water_intake_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/weather_provider.dart';
import '../../services/weather_service.dart';
import '../../shared/widgets/bubble_animation.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/widgets/liquid_progress_circle.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _addWater(int ml) async {
    await ref.read(waterIntakeListProvider.notifier).addIntake(ml);
    if (!mounted) return;
    _showSnack(ml);
  }

  void _showSnack(int ml) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Text('💧', style: TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text('+${ml}ml added!',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ]),
      backgroundColor: AppColors.aqua,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _showCustomDialog() async {
    int? custom;
    final ctrl = TextEditingController();
    await showDialog<int>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Custom Amount',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter ml (e.g. 350)',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
            suffixText: 'ml',
            suffixStyle: const TextStyle(color: AppColors.aqua),
            filled: true,
            fillColor: Colors.white.withOpacity(0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
              // dismiss only the dialog
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () {
              custom = int.tryParse(ctrl.text);
              Navigator.of(dialogCtx).pop(); // dismiss only the dialog
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.aqua,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (custom != null && custom! > 0) _addWater(custom!);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final todayMl = ref.watch(todayIntakeProvider);
    final progress = ref.watch(hydrationProgressProvider);
    final isDark = context.isDark;

    return Scaffold(
      body: BubbleAnimation(
        count: 10,
        child: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.darkGradient
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE3F2FD), Color(0xFFF0F9FF)],
                  ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(profile.name)),
                SliverToBoxAdapter(
                    child: _buildProgressSection(todayMl, profile.dailyGoalMl, progress)),
                SliverToBoxAdapter(child: _buildWeatherCard()),
                SliverToBoxAdapter(child: _buildQuickAddSection()),
                SliverToBoxAdapter(child: _buildTodayLog()),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    final hour = DateTime.now().hour;
    final greeting =
        hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greeting,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.6),
                        letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(name,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: const Text('💧', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, curve: Curves.easeOut);
  }

  Widget _buildProgressSection(int todayMl, int goalMl, double progress) {
    final message = AppConstants.getMotivationalMessage(progress);
    final pct = (progress * 100).clamp(0, 100).toStringAsFixed(0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            LiquidProgressCircle(
              progress: progress,
              size: 220,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    todayMl.mlFormattedShort,
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  Text('of ${goalMl.mlFormattedShort}',
                      style: TextStyle(
                          fontSize: 13, color: Colors.white.withOpacity(0.6))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.aqua.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$pct%',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.aqua,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 600.ms)
        .scale(begin: const Offset(0.9, 0.9));
  }

  // ── Real weather card ─────────────────────────────────────────────────────────
  Widget _buildWeatherCard() {
    final weatherAsync = ref.watch(weatherProvider);

    return weatherAsync.when(
      loading: () => GlassCard(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    width: 120,
                    height: 14,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(
                    width: 200,
                    height: 10,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ],
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (weather) {
        if (weather == null) return const SizedBox.shrink();
        return _WeatherCard(weather: weather)
            .animate()
            .fadeIn(delay: 300.ms, duration: 500.ms)
            .slideX(begin: 0.1);
      },
    );
  }

  Widget _buildQuickAddSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Add',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ...AppConstants.quickAddAmounts
                  .map((ml) => QuickAddButton(amountMl: ml, onTap: () => _addWater(ml))),
              QuickAddButton(amountMl: 0, isCustom: true, onTap: _showCustomDialog),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms);
  }

  Widget _buildTodayLog() {
    final todayEntries =
        ref.watch(waterIntakeListProvider.notifier).todayEntries;
    final count = todayEntries.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Today's Log",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18)),
              // Plain count — no tappable "View All" here
              Text(
                count == 0 ? 'No entries yet' : '$count entries',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (todayEntries.isEmpty)
            _EmptyLogState()
          else
            // Show first 5 preview entries
            ...todayEntries.take(5).map((e) => _LogItem(
                  amountMl: e.amountMl,
                  time: DateFormat('h:mm a').format(e.timestamp),
                  onDelete: () =>
                      ref.read(waterIntakeListProvider.notifier).removeIntake(e.id),
                )),
          if (count > 5)
            GestureDetector(
              onTap: () => context.push(AppRoutes.log),
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.aqua.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.aqua.withOpacity(0.06),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${count - 5} more entries — tap to view all →',
                  style: const TextStyle(
                      color: AppColors.aqua,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 500.ms);
  }
}

// ── Weather Card Widget ───────────────────────────────────────────────────────
class _WeatherCard extends StatelessWidget {
  final WeatherData weather;
  const _WeatherCard({required this.weather});

  Color get _tempColor {
    if (weather.temperatureCelsius >= 35) return AppColors.error;
    if (weather.temperatureCelsius >= 28) return AppColors.warning;
    if (weather.temperatureCelsius >= 18) return AppColors.waterGood;
    return AppColors.aquaLight;
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Temp block
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_tempColor.withOpacity(0.3), _tempColor.withOpacity(0.1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _tempColor.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(weather.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 4),
                Text(
                  '${weather.temperatureCelsius.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    color: _tempColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      weather.city,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      weather.description,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  weather.hydrationTip,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 12,
                      height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLogState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Text('🫗', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          const Text('No water logged yet',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 6),
          Text('Tap Quick Add above to start tracking!',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        ],
      ),
    );
  }
}

class _LogItem extends StatelessWidget {
  final int amountMl;
  final String time;
  final VoidCallback onDelete;

  const _LogItem({required this.amountMl, required this.time, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: AppColors.glowGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Text('💧', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('+${amountMl}ml',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                Text(time,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline,
                color: Colors.white.withOpacity(0.3), size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
