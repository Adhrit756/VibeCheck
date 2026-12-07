import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../models/habit_model.dart';

class OnboardingFlow extends StatefulWidget {
  final void Function({
    required HabitItem firstHabit,
    required String handle,
    required bool leaderboardOptIn,
  }) onFinished;

  const OnboardingFlow({super.key, required this.onFinished});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _step = 0;

  HabitType _selectedType = HabitType.micro;
  final TextEditingController _habitController = TextEditingController();

  final TextEditingController _handleController =
      TextEditingController(text: 'MainCharacter_${DateTime.now().second}');
  final TextEditingController _partnerCodeController = TextEditingController();
  bool _leaderboardOptIn = true;

  @override
  void dispose() {
    _pageController.dispose();
    _habitController.dispose();
    _handleController.dispose();
    _partnerCodeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step < 3) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _requestAndroidNotifications() async {
    await Permission.notification.request();
    _nextStep();
  }

  void _finish() {
    final title = _habitController.text.trim().isEmpty
        ? (_selectedType == HabitType.micro
            ? 'Drink 1 glass of water right after waking up'
            : 'Doomscrolling past midnight')
        : _habitController.text.trim();

    final firstHabit = HabitItem(
      id: const Uuid().v4(),
      type: _selectedType,
      title: title,
      isEncrypted: _selectedType == HabitType.reverse,
      streakStartedAt: DateTime.now().subtract(const Duration(hours: 6)),
    );

    widget.onFinished(
      firstHabit: firstHabit,
      handle: _handleController.text.trim().isEmpty
          ? 'AnonHype_77'
          : _handleController.text.trim(),
      leaderboardOptIn: _leaderboardOptIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index <= _step
                            ? AppTheme.neonLime
                            : AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1ValueProp(),
                  _buildStep2FirstHabit(),
                  _buildStep3NotificationPrimer(),
                  _buildStep4Accountability(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1ValueProp() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.electricPurple.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '✨ ZERO TOXIC HUSTLE',
              style: TextStyle(
                color: AppTheme.neonLime,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tiny wins.\nReverse streaks.\nTotally valid progress.',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Stack 2-minute micro-habits to build momentum, and track bad habits in reverse—celebrating every single hour you dodge a trigger. No shame, just hype.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textMuted,
              height: 1.5,
            ),
          ),
          const Spacer(),
          _primaryButton('Let’s Lock In →', _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep2FirstHabit() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pick your first move',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep it so easy it feels illegal to skip, or start a clean clock on a habit you’re ready to drop.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _typeCard(
                  type: HabitType.micro,
                  title: 'Micro-Habit',
                  subtitle: 'Build a tiny daily win',
                  icon: Icons.bolt_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _typeCard(
                  type: HabitType.reverse,
                  title: 'Reverse Streak',
                  subtitle: 'Avoid a trigger (Encrypted)',
                  icon: Icons.shield_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _habitController,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppTheme.cardDark,
              hintText: _selectedType == HabitType.micro
                  ? 'e.g., Read 2 pages or stretch 60 secs'
                  : 'e.g., Late-night doomscrolling or impulse spending',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_selectedType == HabitType.reverse) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: AppTheme.neonLime),
                SizedBox(width: 6),
                Text(
                  'End-to-end AES encrypted on your device.',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ],
          const Spacer(),
          _primaryButton('Save & Continue →', _nextStep),
        ],
      ),
    );
  }

  Widget _buildStep3NotificationPrimer() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppTheme.neonLime.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Text('🔥', style: TextStyle(fontSize: 32)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VibeCheck Hype Squad',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '“7 days clean?! Main character energy unlocked. Claim your +2x multiplier!”',
                        style:
                            TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Want your hype squad in your corner?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          const Text(
            'We only ping you for streak milestone celebrations and gentle nudges so your hard-earned multiplier never goes mid.',
            style: TextStyle(
                color: AppTheme.textMuted, fontSize: 15, height: 1.5),
          ),
          const Spacer(),
          _primaryButton('Turn On Hype Alerts', _requestAndroidNotifications),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _nextStep,
              child: const Text(
                'Skip for now',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep4Accountability() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Squad & Privacy',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pick an alias for weekly leaderboards and optionally link an accountability bestie.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          const Text('Public Leaderboard Alias',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _handleController,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppTheme.cardDark,
              prefixIcon: const Icon(Icons.alternate_email),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Join Weekly Hype Leaderboard'),
            subtitle: const Text(
              'Resets every Monday. Your private habits stay hidden.',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            activeThumbColor: AppTheme.neonLime,
            value: _leaderboardOptIn,
            onChanged: (val) => setState(() => _leaderboardOptIn = val),
          ),
          const SizedBox(height: 16),
          const Text('Accountability Partner Invite Code (Optional)',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _partnerCodeController,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppTheme.cardDark,
              hintText: 'Paste friend code (e.g., VIBE-8492)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const Spacer(),
          _primaryButton('Enter Dashboard 🚀', _finish),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _finish,
              child: const Text(
                'Skip partner setup',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeCard({
    required HabitType type,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppTheme.neonLime : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: isSelected ? AppTheme.neonLime : AppTheme.textMuted,
                size: 28),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.neonLime,
          foregroundColor: Colors.black,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
