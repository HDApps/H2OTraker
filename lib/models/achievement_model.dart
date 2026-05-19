class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final AchievementCategory category;
  final int requiredValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.requiredValue,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  AchievementModel copyWith({bool? isUnlocked, DateTime? unlockedAt}) {
    return AchievementModel(
      id: id,
      title: title,
      description: description,
      emoji: emoji,
      category: category,
      requiredValue: requiredValue,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  static List<AchievementModel> get allAchievements => [
        const AchievementModel(
          id: 'first_drop',
          title: 'First Drop',
          description: 'Log your first water intake',
          emoji: '💧',
          category: AchievementCategory.milestone,
          requiredValue: 1,
        ),
        const AchievementModel(
          id: 'streak_3',
          title: 'Thirsty Thursday',
          description: 'Maintain a 3-day streak',
          emoji: '🔥',
          category: AchievementCategory.streak,
          requiredValue: 3,
        ),
        const AchievementModel(
          id: 'streak_7',
          title: 'Week Warrior',
          description: 'Maintain a 7-day streak',
          emoji: '⚡',
          category: AchievementCategory.streak,
          requiredValue: 7,
        ),
        const AchievementModel(
          id: 'streak_14',
          title: 'Fortnight Flow',
          description: 'Maintain a 14-day streak',
          emoji: '🌊',
          category: AchievementCategory.streak,
          requiredValue: 14,
        ),
        const AchievementModel(
          id: 'streak_30',
          title: 'Monthly Master',
          description: 'Maintain a 30-day streak',
          emoji: '🏆',
          category: AchievementCategory.streak,
          requiredValue: 30,
        ),
        const AchievementModel(
          id: 'total_5l',
          title: 'Ocean Drop',
          description: 'Drink 5 liters total',
          emoji: '🌊',
          category: AchievementCategory.total,
          requiredValue: 5000,
        ),
        const AchievementModel(
          id: 'goal_5x',
          title: 'Goal Getter',
          description: 'Reach your daily goal 5 times',
          emoji: '🎯',
          category: AchievementCategory.goal,
          requiredValue: 5,
        ),
        const AchievementModel(
          id: 'goal_30x',
          title: 'Hydration Hero',
          description: 'Reach your daily goal 30 times',
          emoji: '🦸',
          category: AchievementCategory.goal,
          requiredValue: 30,
        ),
      ];
}

enum AchievementCategory { milestone, streak, total, goal }
