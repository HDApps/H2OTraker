class AppConstants {
  // Hydration Defaults
  static const int defaultDailyGoalMl = 2500;
  static const int minDailyGoalMl = 500;
  static const int maxDailyGoalMl = 6000;

  // Quick Add Amounts
  static const List<int> quickAddAmounts = [100, 250, 500];

  // Storage Keys
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyProfileSetupDone = 'profile_setup_done';
  static const String keyThemeMode = 'theme_mode';
  static const String keyDailyGoal = 'daily_goal';
  static const String keyReminderEnabled = 'reminder_enabled';
  static const String keyReminderInterval = 'reminder_interval';
  static const String keyStreakCount = 'streak_count';
  static const String keyLastActiveDate = 'last_active_date';
  static const String keyTotalIntake = 'total_intake';
  static const String keyCurrentStreak = 'current_streak';
  static const String keyBestStreak = 'best_streak';
  static const String keyUserName = 'user_name';
  static const String keyUserWeight = 'user_weight';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // Notification IDs
  static const int reminderNotificationId = 1001;
  static const String reminderChannelId = 'h2o_reminders';
  static const String reminderChannelName = 'Hydration Reminders';

  // Animation Durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 350);
  static const Duration slowAnimation = Duration(milliseconds: 600);
  static const Duration pageTransition = Duration(milliseconds: 400);

  // Achievement Thresholds
  static const List<int> streakMilestones = [3, 7, 14, 21, 30, 60, 100];
  static const List<int> intakeMilestones = [1000, 5000, 10000, 25000, 50000, 100000];

  // Body weight to water ratio (30ml per kg)
  static const double mlPerKg = 30.0;

  // Motivational messages based on percentage
  static const List<String> motivationalMessages = [
    "Start your hydration journey! 💧",
    "Good start! Keep drinking! 🌊",
    "You're doing great! Stay hydrated! 💙",
    "Halfway there! Keep it up! 🏆",
    "Almost done! Just a little more! ⚡",
    "You crushed it! Goal reached! 🎉",
  ];

  static String getMotivationalMessage(double percentage) {
    if (percentage <= 0) return motivationalMessages[0];
    if (percentage < 0.25) return motivationalMessages[1];
    if (percentage < 0.5) return motivationalMessages[2];
    if (percentage < 0.75) return motivationalMessages[3];
    if (percentage < 1.0) return motivationalMessages[4];
    return motivationalMessages[5];
  }
}
