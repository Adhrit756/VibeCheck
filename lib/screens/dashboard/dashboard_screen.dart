import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../models/habit_model.dart';

class DashboardScreen extends StatefulWidget {
  final List<HabitItem> initialHabits;
  final String userHandle;
  final bool initialLeaderboardOptIn;

  const DashboardScreen({
    super.key,
    required this.initialHabits,
    required this.userHandle,
    required this.initialLeaderboardOptIn,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<HabitItem> _habits;
  late bool _leaderboardOptIn;
  final int _streakDays = 7;
  int _totalPoints = 1420;
  int _weeklyPoints = 480;
  final double _multiplier = 1.5;
  int _selectedDayIndex = 6;
  Timer? _clockTicker;

  @override
  void initState() {
    super.initState();
    _habits = [
      ...widget.initialHabits,
      HabitItem(
        id: 'demo-micro-1',
        type: HabitType.micro,
        title: 'Write 3 priority tasks for today',
        streakStartedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      HabitItem(
        id: 'demo-reverse-1',
        type: HabitType.reverse,
        title: 'Zero sugary energy drinks',
        isEncrypted: true,
        streakStartedAt:
            DateTime.now().subtract(const Duration(days: 12, hours: 9)),
      ),
    ];
    _leaderboardOptIn = widget.initialLeaderboardOptIn;

    _clockTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTicker?.cancel();
    super.dispose();
  }

  void _toggleMicroHabit(int index) {
    final habit = _habits[index];
    final nextState = !habit.isCompletedToday;
    final earned = (50 * _multiplier).round();

    setState(() {
      _habits[index] = habit.copyWith(isCompletedToday: nextState);
      if (nextState) {
        _totalPoints += earned;
        _weeklyPoints += earned;
      } else {
        _totalPoints -= earned;
        _weeklyPoints -= earned;
      }
    });

    if (nextState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.cardDark,
          behavior: SnackBarBehavior.floating,
          content: Text(
            '🔥 Totally valid! +$earned pts (${_multiplier}x streak boost)',
            style: const TextStyle(
                color: AppTheme.neonLime, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  void _openSlipUpModal(int index) {
    final habit = _habits[index];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'No shame, just data. 🧠',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              Text(
                'You went ${habit.formattedReverseDuration} clean on "${habit.title}". One slip-up doesn’t erase your growth—it just resets the timer for your next run.',
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 15, height: 1.45),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.coralAlert,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    setState(() {
                      _habits[index] = habit.copyWith(
                        streakStartedAt: DateTime.now(),
                        slipUpCount: habit.slipUpCount + 1,
                      );
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppTheme.cardDark,
                        content: Text(
                          'Clock restarted! You’re still in the game. Let’s run it back.',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                  child: const Text('Reset Clock & Keep Going',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('False alarm, keep my streak!',
                      style: TextStyle(color: AppTheme.neonLime)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openAddHabitDialog() {
    HabitType newType = HabitType.micro;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardDark,
          title: const Text('Add New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<HabitType>(
                segments: const [
                  ButtonSegment(
                      value: HabitType.micro, label: Text('Micro-Habit')),
                  ButtonSegment(
                      value: HabitType.reverse, label: Text('Reverse Streak')),
                ],
                selected: {newType},
                onSelectionChanged: (val) =>
                    setDialogState(() => newType = val.first),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: newType == HabitType.micro
                      ? 'e.g., Floss 1 tooth'
                      : 'e.g., Bite nails',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.neonLime,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _habits.add(
                      HabitItem(
                        id: const Uuid().v4(),
                        type: newType,
                        title: controller.text.trim(),
                        isEncrypted: newType == HabitType.reverse,
                        streakStartedAt: DateTime.now(),
                      ),
                    );
                  });
                }
                Navigator.pop(ctx);
              },
              child: const Text('Lock In'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final microHabits =
        _habits.where((h) => h.type == HabitType.micro).toList();
    final reverseHabits =
        _habits.where((h) => h.type == HabitType.reverse).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bgDark,
        elevation: 0,
        title: Row(
          children: [
            const Text('VibeCheck',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.neonLime.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_multiplier}x BOOST',
                style: const TextStyle(
                    color: AppTheme.neonLime,
                    fontSize: 11,
                    fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded,
                    color: AppTheme.neonLime, size: 18),
                const SizedBox(width: 4),
                Text('$_totalPoints',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Privacy & Squad Settings',
            onPressed: _openPrivacyModal,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.neonLime,
        foregroundColor: Colors.black,
        onPressed: _openAddHabitDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Move',
            style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _buildStreakAndCalendarHeader(),
          const SizedBox(height: 24),
          _sectionHeader('REVERSE STREAKS', 'Clean clocks ticking'),
          const SizedBox(height: 10),
          ...reverseHabits.map((habit) {
            final realIndex = _habits.indexOf(habit);
            return _buildReverseStreakCard(habit, realIndex);
          }),
          const SizedBox(height: 20),
          _sectionHeader('TODAY’S MICRO-HABITS', 'Easy wins only'),
          const SizedBox(height: 10),
          ...microHabits.map((habit) {
            final realIndex = _habits.indexOf(habit);
            return _buildMicroHabitTile(habit, realIndex);
          }),
          const SizedBox(height: 24),
          _sectionHeader('MILESTONE BADGES', 'Flex your consistency'),
          const SizedBox(height: 10),
          _buildBadgesRow(),
          const SizedBox(height: 24),
          _sectionHeader('WEEKLY HYPE BOARD', 'Resets Monday • Opt-in'),
          const SizedBox(height: 10),
          _buildLeaderboardCard(),
        ],
      ),
    );
  }

  Widget _buildStreakAndCalendarHeader() {
    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.electricPurple.withValues(alpha: 0.35),
            AppTheme.cardDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT STREAK',
                    style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$_streakDays Days',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Totally valid 🔥',
                        style: TextStyle(
                            color: AppTheme.neonLime,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final day = now.subtract(Duration(days: 6 - i));
              final isSelected = i == _selectedDayIndex;
              final isValidDay = i != 2;
              return GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = i),
                child: Container(
                  width: 42,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.neonLime
                        : AppTheme.bgDark.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('E').format(day).substring(0, 1),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.black : AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        isValidDay
                            ? Icons.check_circle_rounded
                            : Icons.remove_circle_outline,
                        size: 16,
                        color: isSelected
                            ? Colors.black
                            : (isValidDay
                                ? AppTheme.neonLime
                                : AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReverseStreakCard(HabitItem habit, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: AppTheme.electricPurple.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lock_rounded,
                        size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        habit.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  habit.formattedReverseDuration,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.neonLime,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.coralAlert,
              side: BorderSide(
                  color: AppTheme.coralAlert.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _openSlipUpModal(index),
            child: const Text('Slip-Up'),
          ),
        ],
      ),
    );
  }

  Widget _buildMicroHabitTile(HabitItem habit, int index) {
    return GestureDetector(
      onTap: () => _toggleMicroHabit(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: habit.isCompletedToday
                ? AppTheme.neonLime.withValues(alpha: 0.6)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              habit.isCompletedToday
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: habit.isCompletedToday
                  ? AppTheme.neonLime
                  : AppTheme.textMuted,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                habit.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  decoration: habit.isCompletedToday
                      ? TextDecoration.lineThrough
                      : null,
                  color: habit.isCompletedToday
                      ? AppTheme.textMuted
                      : AppTheme.textPrimary,
                ),
              ),
            ),
            Text(
              '+${(50 * _multiplier).round()}',
              style: const TextStyle(
                  color: AppTheme.neonLime,
                  fontWeight: FontWeight.bold,
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgesRow() {
    return Row(
      children: [
        _badgeCard(
          emoji: '⚡',
          title: '7-Day Starter',
          subtitle: 'Unlocked!',
          unlocked: _streakDays >= 7,
        ),
        const SizedBox(width: 12),
        _badgeCard(
          emoji: '👑',
          title: '30-Day Major Unlock',
          subtitle: '${30 - _streakDays}d to go',
          unlocked: _streakDays >= 30,
        ),
      ],
    );
  }

  Widget _badgeCard({
    required String emoji,
    required String title,
    required String subtitle,
    required bool unlocked,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked
                ? AppTheme.neonLime.withValues(alpha: 0.5)
                : Colors.white10,
          ),
        ),
        child: Row(
          children: [
            Opacity(
              opacity: unlocked ? 1.0 : 0.35,
              child: Text(emoji, style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(subtitle,
                      style: TextStyle(
                          color: unlocked
                              ? AppTheme.neonLime
                              : AppTheme.textMuted,
                          fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardCard() {
    if (!_leaderboardOptIn) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Ghost Mode active. Toggle on to compete anonymously on the weekly board.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _leaderboardOptIn = true),
              child: const Text('Opt In',
                  style: TextStyle(color: AppTheme.neonLime)),
            ),
          ],
        ),
      );
    }

    final entries = [
      {'rank': 1, 'handle': 'ZenGoblin_22', 'pts': 640},
      {'rank': 2, 'handle': widget.userHandle, 'pts': _weeklyPoints, 'me': true},
      {'rank': 3, 'handle': 'HydrationStation', 'pts': 410},
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: entries.map((e) {
          final isMe = e['me'] == true;
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isMe
                  ? AppTheme.neonLime.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text('#${e['rank']}',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: isMe ? AppTheme.neonLime : AppTheme.textMuted)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${e['handle']}${isMe ? ' (You)' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text('${e['pts']} pts',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _openPrivacyModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Privacy & Vault Controls',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show on Weekly Leaderboard'),
                subtitle: const Text('Uses your anonymized handle only'),
                activeThumbColor: AppTheme.neonLime,
                value: _leaderboardOptIn,
                onChanged: (val) {
                  setModalState(() => _leaderboardOptIn = val);
                  setState(() => _leaderboardOptIn = val);
                },
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.enhanced_encryption,
                    color: AppTheme.neonLime),
                title: Text('Reverse-Streak Vault'),
                subtitle: Text(
                    'All bad-habit triggers are encrypted locally with AES-256 before cloud sync.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: AppTheme.textMuted),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}
