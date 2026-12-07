enum HabitType { micro, reverse }

class HabitItem {
  final String id;
  final HabitType type;
  final String title;
  final bool isEncrypted;
  final bool isCompletedToday;
  final DateTime streakStartedAt;
  final int slipUpCount;
  final int priority;

  HabitItem({
    required this.id,
    required this.type,
    required this.title,
    this.isEncrypted = false,
    this.isCompletedToday = false,
    required this.streakStartedAt,
    this.slipUpCount = 0,
    this.priority = 0,
  });

  Duration get cleanDuration => DateTime.now().difference(streakStartedAt);

  String get formattedReverseDuration {
    final diff = cleanDuration;
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    if (days > 0) return '${days}d ${hours}h ${mins}m';
    return '${hours}h ${mins}m';
  }

  HabitItem copyWith({
    bool? isCompletedToday,
    DateTime? streakStartedAt,
    int? slipUpCount,
  }) {
    return HabitItem(
      id: id,
      type: type,
      title: title,
      isEncrypted: isEncrypted,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      streakStartedAt: streakStartedAt ?? this.streakStartedAt,
      slipUpCount: slipUpCount ?? this.slipUpCount,
      priority: priority,
    );
  }
}
