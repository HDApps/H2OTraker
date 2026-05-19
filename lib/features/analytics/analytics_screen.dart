import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/water_intake_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../shared/widgets/glass_card.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _tab = 0; // 0 = Week, 1 = Month
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  void _prevMonth() => setState(() {
        _selectedMonth =
            DateTime(_selectedMonth.year, _selectedMonth.month - 1);
      });

  void _nextMonth() {
    if (_isCurrentMonth) return;
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final notifier = ref.watch(waterIntakeListProvider.notifier);
    final todayMl = ref.watch(todayIntakeProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildTabBar()),
              if (_tab == 0) ...[
                SliverToBoxAdapter(
                    child: _buildWeekSummary(todayMl, notifier, profile)),
                SliverToBoxAdapter(
                    child: _buildWeekChart(notifier, profile.dailyGoalMl)),
                SliverToBoxAdapter(child: _buildStreakCard(profile)),
              ] else ...[
                SliverToBoxAdapter(child: _buildMonthNavigator()),
                SliverToBoxAdapter(
                    child: _buildMonthContent(notifier, profile.dailyGoalMl)),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: const Text('Analytics',
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
      ).animate().fadeIn(duration: 400.ms);

  // ── Tab bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    const tabs = ['Week', 'Month'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: GlassCard(
        padding: const EdgeInsets.all(4),
        borderRadius: 16,
        child: Row(
          children: List.generate(tabs.length, (i) {
            final active = i == _tab;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: active ? AppColors.oceanGradient : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      color: active ? Colors.white : Colors.white54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // WEEK TAB
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildWeekSummary(int todayMl, WaterIntakeNotifier notifier, profile) {
    final summaries = notifier.getDailySummary(7);
    final avg = summaries.isEmpty
        ? 0
        : (summaries.fold(0, (s, e) => s + e.totalMl) / 7).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Expanded(child: _StatCard(label: 'Today', value: '${todayMl}ml', emoji: '💧')),
          const SizedBox(width: 12),
          Expanded(child: _StatCard(label: '7-day Avg', value: '${avg}ml', emoji: '📊')),
          const SizedBox(width: 12),
          Expanded(
              child: _StatCard(
                  label: 'Streak', value: '${profile.currentStreak}d', emoji: '🔥')),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildWeekChart(WaterIntakeNotifier notifier, int goal) {
    final summaries = notifier.getDailySummary(7);
    final maxVal =
        summaries.map((e) => e.totalMl).fold(0, (a, b) => a > b ? a : b);

    final groups = summaries.asMap().entries.map((entry) {
      final i = entry.key;
      final s = entry.value;
      final reached = s.totalMl >= goal;
      return BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: s.totalMl.toDouble(),
          width: 28,
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: reached
                ? [AppColors.aqua, AppColors.cyan]
                : [AppColors.oceanBlue, AppColors.gradientMid],
          ),
        ),
      ]);
    }).toList();

    return _ChartCard(
      title: 'This Week',
      child: BarChart(
        BarChartData(
          barGroups: groups,
          maxY: (maxVal * 1.25).clamp(goal.toDouble(), double.infinity),
          gridData: _gridData(goal),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, _) {
                  final i = v.toInt();
                  if (i < 0 || i >= summaries.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('EEE').format(summaries[i].date),
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 11),
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: _goalLine(goal),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStreakCard(profile) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Current Streak',
                    style: TextStyle(color: Colors.white54, fontSize: 13)),
                Text('${profile.currentStreak} days',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Best', style: TextStyle(color: Colors.white54, fontSize: 13)),
              Text('${profile.bestStreak}d',
                  style: const TextStyle(
                      color: AppColors.aqua,
                      fontWeight: FontWeight.w700,
                      fontSize: 18)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // MONTH TAB
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildMonthNavigator() {
    final label = DateFormat('MMMM yyyy').format(_selectedMonth);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // ◀ Prev
            IconButton(
              icon: const Icon(Icons.chevron_left, color: AppColors.aqua),
              onPressed: _prevMonth,
            ),
            // Month label
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
            ),
            // ▶ Next — disabled on current month
            IconButton(
              icon: Icon(Icons.chevron_right,
                  color: _isCurrentMonth
                      ? Colors.white24
                      : AppColors.aqua),
              onPressed: _isCurrentMonth ? null : _nextMonth,
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildMonthContent(WaterIntakeNotifier notifier, int goal) {
    final summaries = notifier.getMonthlySummary(
        _selectedMonth.year, _selectedMonth.month);
    final totalMl = summaries.fold(0, (s, e) => s + e.totalMl);
    final hasData = totalMl > 0;

    if (!hasData) {
      return _MonthEmptyState(month: DateFormat('MMMM').format(_selectedMonth))
          .animate()
          .fadeIn(duration: 400.ms)
          .scale(begin: const Offset(0.9, 0.9));
    }

    final avg = (totalMl / summaries.length).round();
    final maxVal = summaries.map((e) => e.totalMl).fold(0, (a, b) => a > b ? a : b);
    final goalDays = summaries.where((e) => e.totalMl >= goal).length;

    return Column(
      children: [
        // Month stat cards
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(
            children: [
              Expanded(child: _StatCard(label: 'Avg/day', value: '${avg}ml', emoji: '📊')),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      label: 'Goal Days',
                      value: '$goalDays/${summaries.length}',
                      emoji: '🎯')),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(label: 'Best Day', value: '${maxVal}ml', emoji: '🏆')),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms),
        // Monthly bar chart
        _buildMonthChart(summaries, maxVal, goal),
      ],
    );
  }

  Widget _buildMonthChart(
      List<DailyIntakeSummary> summaries, int maxVal, int goal) {
    // Show day-number labels only at: 1, 5, 10, 15, 20, 25, last day
    final lastDay = summaries.length;
    final labelDays = {1, 5, 10, 15, 20, 25, lastDay};

    final groups = summaries.asMap().entries.map((entry) {
      final i = entry.key;
      final s = entry.value;
      final reached = s.totalMl >= goal;
      return BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: s.totalMl.toDouble(),
          width: 7,
          borderRadius: BorderRadius.circular(4),
          gradient: s.totalMl == 0
              ? null
              : LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: reached
                      ? [AppColors.aqua, AppColors.cyan]
                      : [AppColors.oceanBlue, AppColors.gradientMid],
                ),
          color: s.totalMl == 0 ? Colors.white.withOpacity(0.06) : null,
        ),
      ]);
    }).toList();

    return _ChartCard(
      title: DateFormat('MMMM yyyy').format(_selectedMonth),
      chartHeight: 200,
      child: BarChart(
        BarChartData(
          barGroups: groups,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, _, rod, __) {
                final day = summaries[group.x].date;
                return BarTooltipItem(
                  '${DateFormat('d MMM').format(day)}\n${rod.toY.toInt()}ml',
                  const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
                );
              },
            ),
          ),
          maxY: (maxVal * 1.25).clamp(goal.toDouble(), double.infinity),
          gridData: _gridData(goal),
          borderData: FlBorderData(show: false),
          groupsSpace: 2,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 1,
                getTitlesWidget: (v, _) {
                  final dayNum = v.toInt() + 1; // 1-indexed
                  if (!labelDays.contains(dayNum)) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          extraLinesData: _goalLine(goal),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  // ── Shared helpers ────────────────────────────────────────────────────────
  FlGridData _gridData(int goal) => FlGridData(
        drawVerticalLine: false,
        horizontalInterval: goal / 2.0,
        getDrawingHorizontalLine: (_) => FlLine(
          color: Colors.white.withOpacity(0.07),
          strokeWidth: 1,
        ),
      );

  ExtraLinesData _goalLine(int goal) => ExtraLinesData(
        horizontalLines: [
          HorizontalLine(
            y: goal.toDouble(),
            color: AppColors.aqua.withOpacity(0.45),
            strokeWidth: 1.5,
            dashArray: [5, 5],
            label: HorizontalLineLabel(
              show: true,
              alignment: Alignment.topRight,
              labelResolver: (_) => ' Goal',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
}

// ══════════════════════════════════════════════════════════════════════════════
// Shared sub-widgets
// ══════════════════════════════════════════════════════════════════════════════

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  final double chartHeight;

  const _ChartCard({required this.title, required this.child, this.chartHeight = 180});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 16),
          SizedBox(height: chartHeight, child: child),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;

  const _StatCard({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _MonthEmptyState extends StatelessWidget {
  final String month;
  const _MonthEmptyState({required this.month});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('📭', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 16),
          Text(
            'No data for $month',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            'Start logging water to see\nyour analytics here!',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
