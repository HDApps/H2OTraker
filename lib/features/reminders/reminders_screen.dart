import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/reminder_model.dart';
import '../../providers/reminder_provider.dart';
import '../../services/notification_service.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/gradient_button.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(reminderListProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Reminders',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    Row(
                      children: [
                        // ── Test notification button ─────────────────────
                        GestureDetector(
                          onTap: () async {
                            await NotificationService().showTestNotification();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: const Text(
                                  '🔔 Test notification sent! Check your status bar.'),
                              backgroundColor: AppColors.aqua,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              duration: const Duration(seconds: 3),
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.aqua.withOpacity(0.3)),
                            ),
                            child: const Icon(Icons.notifications_active_outlined,
                                color: AppColors.aqua, size: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // ── Add reminder button ──────────────────────────
                        GestureDetector(
                          onTap: () => _showAddReminderSheet(context, ref),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: AppColors.glowGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child:
                                const Icon(Icons.add, color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms),
              // Content
              Expanded(
                child: reminders.isEmpty
                    ? _EmptyReminders(onAdd: () => _showAddReminderSheet(context, ref))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: reminders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _ReminderCard(
                          reminder: reminders[i],
                          onToggle: () => ref
                              .read(reminderListProvider.notifier)
                              .toggleReminder(reminders[i].id),
                          onDelete: () => ref
                              .read(reminderListProvider.notifier)
                              .deleteReminder(reminders[i].id),
                        ).animate().fadeIn(delay: (i * 80).ms).slideX(begin: 0.1),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddReminderSheet(BuildContext context, WidgetRef ref) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.aqua),
        ),
        child: child!,
      ),
    );
    if (picked == null || !context.mounted) return;
    final reminder = ref.read(reminderListProvider.notifier).createDefault();
    await ref.read(reminderListProvider.notifier).addReminder(
          reminder.copyWith(hour: picked.hour, minute: picked.minute),
        );
  }
}

class _ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          // Time block
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: reminder.isEnabled
                  ? AppColors.glowGradient
                  : const LinearGradient(colors: [Color(0xFF2A2A3A), Color(0xFF1A1A2A)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              reminder.timeFormatted,
              style: TextStyle(
                color: reminder.isEnabled ? Colors.white : Colors.white38,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.label,
                    style: TextStyle(
                        color: reminder.isEnabled ? Colors.white : Colors.white38,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  reminder.activeDaysShort.join(' · '),
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.4), fontSize: 11),
                ),
              ],
            ),
          ),
          // Toggle
          Switch.adaptive(
            value: reminder.isEnabled,
            onChanged: (_) => onToggle(),
            activeColor: AppColors.aqua,
          ),
          // Delete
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

class _EmptyReminders extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyReminders({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⏰', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 20),
          const Text('No Reminders Set',
              style: TextStyle(
                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(
            'Add a reminder to stay\nconsistently hydrated!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          GradientButton(label: 'Add Reminder', icon: Icons.add, onTap: onAdd, width: 200),
        ],
      ),
    );
  }
}
