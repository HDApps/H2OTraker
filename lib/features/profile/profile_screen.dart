import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile_model.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_button.dart';

// ── Notification permission status provider ───────────────────────────────────
final notificationPermissionProvider = FutureProvider<PermissionStatus>((ref) async {
  return Permission.notification.status;
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

// ── Add WidgetsBindingObserver to detect when app returns from system settings ─
class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with WidgetsBindingObserver {
  late TextEditingController _nameCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _goalCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // register lifecycle listener
    final p = ref.read(userProfileProvider);
    _nameCtrl = TextEditingController(text: p.name);
    _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(0));
    _goalCtrl = TextEditingController(text: p.dailyGoalMl.toString());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // always unregister
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  /// Called whenever the app lifecycle changes (e.g. returns from system settings)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-fetch the real system permission state so UI updates automatically
      ref.invalidate(notificationPermissionProvider);
    }
  }

  Future<void> _saveProfile() async {
    final notifier = ref.read(userProfileProvider.notifier);
    await notifier.updateName(_nameCtrl.text.trim());
    await notifier.updateWeight(double.tryParse(_weightCtrl.text) ?? 70);
    final g = int.tryParse(_goalCtrl.text) ?? AppConstants.defaultDailyGoalMl;
    await notifier.updateDailyGoal(
        g.clamp(AppConstants.minDailyGoalMl, AppConstants.maxDailyGoalMl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Profile saved! 🎉'),
      backgroundColor: AppColors.aqua,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  // ── Toggle handler with system permission awareness ───────────────────────
  Future<void> _handleNotificationToggle(bool wantsOn, bool systemGranted) async {
    if (wantsOn) {
      if (!systemGranted) {
        // System permission denied → user must enable it from OS settings
        await openAppSettings();
        // When app resumes, didChangeAppLifecycleState will refresh the provider
      } else {
        // System already granted → just enable at app level
        await ref.read(userProfileProvider.notifier).toggleNotifications(true);
      }
    } else {
      // Turning OFF — only meaningful if system is granted (app-level disable)
      await ref.read(userProfileProvider.notifier).toggleNotifications(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final themeNotifier = ref.read(themeModeProvider.notifier);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final totalLiters = (profile.totalIntakeMl / 1000).toStringAsFixed(1);
    final permAsync = ref.watch(notificationPermissionProvider);
    final reminders = ref.watch(reminderListProvider);

    return Scaffold(
      body: Container(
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
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(profile, totalLiters, isDark)),
              SliverToBoxAdapter(child: _buildStatsRow(profile)),
              // ── Warning banner when system permission is off but reminders exist ─
              SliverToBoxAdapter(
                child: permAsync.maybeWhen(
                  data: (status) {
                    final denied = !status.isGranted;
                    final hasReminders = reminders.isNotEmpty;
                    if (denied && hasReminders) {
                      return _NotificationWarningBanner(
                              reminderCount: reminders.length)
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: -0.08);
                    }
                    return const SizedBox.shrink();
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
              SliverToBoxAdapter(child: _buildProfileForm(isDark)),
              SliverToBoxAdapter(
                child: _buildSettingsCard(
                    isDark, themeNotifier, permAsync, profile),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(UserProfileModel p, String totalL, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.oceanGradient,
              boxShadow: [
                BoxShadow(
                    color: AppColors.aqua.withOpacity(0.4),
                    blurRadius: 24,
                    spreadRadius: 4),
              ],
            ),
            child: const Center(child: Text('🧑', style: TextStyle(fontSize: 44))),
          ),
          const SizedBox(height: 14),
          Text(p.name,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.textDark)),
          const SizedBox(height: 4),
          Text('Total: ${totalL}L consumed',
              style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black45, fontSize: 13)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.92, 0.92));
  }

  // ── Stats row ──────────────────────────────────────────────────────────────
  Widget _buildStatsRow(UserProfileModel p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Expanded(
              child: _StatTile(label: 'Streak', value: '${p.currentStreak}d', emoji: '🔥')),
          const SizedBox(width: 12),
          Expanded(
              child: _StatTile(label: 'Best', value: '${p.bestStreak}d', emoji: '🏆')),
          const SizedBox(width: 12),
          Expanded(
              child: _StatTile(label: 'Goal', value: '${p.dailyGoalMl}ml', emoji: '🎯')),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }

  // ── Profile form ───────────────────────────────────────────────────────────
  Widget _buildProfileForm(bool isDark) {
    final labelColor = isDark ? Colors.white : AppColors.textDark;
    final hintColor = isDark ? Colors.white38 : Colors.black38;

    InputDecoration deco(String hint, {String suffix = ''}) => InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: hintColor),
          suffixText: suffix.isEmpty ? null : suffix,
          suffixStyle: const TextStyle(color: AppColors.aqua),
          filled: true,
          fillColor: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.black.withOpacity(0.04),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.aqua, width: 1.5),
          ),
        );

    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile Settings',
              style: TextStyle(
                  color: labelColor, fontWeight: FontWeight.w700, fontSize: 17)),
          const SizedBox(height: 20),
          _FormLabel(label: 'Name', color: labelColor),
          const SizedBox(height: 8),
          TextField(
              controller: _nameCtrl,
              style: TextStyle(color: labelColor),
              decoration: deco('Your name')),
          const SizedBox(height: 16),
          _FormLabel(label: 'Weight', color: labelColor),
          const SizedBox(height: 8),
          TextField(
              controller: _weightCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: labelColor),
              decoration: deco('70', suffix: 'kg')),
          const SizedBox(height: 16),
          _FormLabel(label: 'Daily Goal', color: labelColor),
          const SizedBox(height: 8),
          TextField(
              controller: _goalCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: labelColor),
              decoration: deco('2500', suffix: 'ml')),
          const SizedBox(height: 24),
          GradientButton(
              label: 'Save Profile',
              icon: Icons.save_outlined,
              onTap: _saveProfile,
              width: double.infinity),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  // ── Settings card ──────────────────────────────────────────────────────────
  Widget _buildSettingsCard(
    bool isDark,
    ThemeModeNotifier themeNotifier,
    AsyncValue<PermissionStatus> permAsync,
    UserProfileModel profile,
  ) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          // Dark mode toggle
          _SettingRow(
            icon: isDark ? Icons.dark_mode : Icons.light_mode_outlined,
            label: 'Dark Mode',
            subtitle: isDark ? 'Currently enabled' : 'Currently disabled',
            trailing: Switch.adaptive(
              value: isDark,
              onChanged: (_) => themeNotifier.toggleTheme(),
              activeTrackColor: AppColors.aqua,
              thumbColor: WidgetStateProperty.all(Colors.white),
            ),
          ),
          _Divider(),

          // ── Notification toggle ──────────────────────────────────────────
          permAsync.when(
            loading: () => const SizedBox(height: 64),
            error: (_, __) => const SizedBox.shrink(),
            data: (status) => _buildNotificationRow(status, profile),
          ),

          _Divider(),
          // App version
          _SettingRow(
            icon: Icons.info_outline,
            label: 'App Version',
            subtitle: 'H2O Tracker v1.0.0',
            trailing: Text('1.0.0',
                style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  // ── Notification row (smart toggle) ───────────────────────────────────────
  Widget _buildNotificationRow(PermissionStatus status, UserProfileModel profile) {
    final systemGranted = status.isGranted;
    // Toggle ON only when BOTH system permission granted AND app-level enabled
    final toggleOn = systemGranted && profile.notificationsEnabled;

    String subtitle;
    Color subtitleColor;
    if (!systemGranted) {
      subtitle = 'System permission required — tap to open settings';
      subtitleColor = AppColors.warning;
    } else if (profile.notificationsEnabled) {
      subtitle = 'Active — reminders will notify you ✓';
      subtitleColor = AppColors.aqua;
    } else {
      subtitle = 'Paused — reminders won\'t trigger';
      subtitleColor = Colors.white54;
    }

    return _SettingRow(
      icon: toggleOn
          ? Icons.notifications_active
          : Icons.notifications_off_outlined,
      iconColor: toggleOn ? AppColors.aqua : AppColors.warning,
      label: 'Notifications',
      subtitle: subtitle,
      subtitleColor: subtitleColor,
      trailing: Switch.adaptive(
        value: toggleOn,
        onChanged: (val) => _handleNotificationToggle(val, systemGranted),
        activeTrackColor: AppColors.aqua,
        thumbColor: WidgetStateProperty.all(Colors.white),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Warning banner (appears above profile form when system permission denied
// and reminders exist)
// ══════════════════════════════════════════════════════════════════════════════
class _NotificationWarningBanner extends StatelessWidget {
  final int reminderCount;
  const _NotificationWarningBanner({required this.reminderCount});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.warning.withOpacity(0.5),
      backgroundColor: AppColors.warning.withOpacity(0.09),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notifications Disabled',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  'You have $reminderCount reminder${reminderCount > 1 ? 's' : ''} set but system notifications are off. They won\'t trigger.',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 11,
                      height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => openAppSettings(),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.warning.withOpacity(0.15),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Enable',
                style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Reusable sub-widgets
// ══════════════════════════════════════════════════════════════════════════════

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  const _StatTile({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
      ]),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String? subtitle;
  final Color? subtitleColor;
  final Widget trailing;

  const _SettingRow({
    required this.icon,
    this.iconColor,
    required this.label,
    this.subtitle,
    this.subtitleColor,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? AppColors.aqua, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                        color: subtitleColor ?? Colors.white54,
                        fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _FormLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600));
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
        height: 1,
        indent: 52,
        endIndent: 16,
        color: Colors.white.withOpacity(0.08));
  }
}
