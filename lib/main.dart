import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef JsonMap = Map<String, dynamic>;
typedef JsonDocRef = DocumentReference<JsonMap>;
typedef JsonDocSnap = DocumentSnapshot<JsonMap>;
typedef JsonQuerySnap = QuerySnapshot<JsonMap>;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const VibeCheckApp());
}

class VibeCheckApp extends StatelessWidget {
  const VibeCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VibeCheck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E12),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF18181F),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const MainDashboard();
        }
        return const OnboardingFlow();
      },
    );
  }
}

// ============================================================================
// 4-STEP ONBOARDING FLOW
// ============================================================================
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _controller = PageController();
  int _page = 0;
  final TextEditingController _nameController = TextEditingController();
  String _selectedVibe = 'Leveling Up';
  bool _isLoading = false;

  Future<void> _finishOnboarding() async {
    setState(() => _isLoading = true);
    try {
      final cred = await FirebaseAuth.instance.signInAnonymously();
      final uid = cred.user!.uid;
      final displayName = _nameController.text.trim().isEmpty
          ? 'VibeSeeker_${uid.substring(0, 4)}'
          : _nameController.text.trim();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'displayName': displayName,
        'vibe': _selectedVibe,
        'points': 50,
        'streak': 1,
        'isPublicOnLeaderboard': true,
        'createdAt': FieldValue.serverTimestamp(),
        'microHabits': [
          {'title': 'Drink 1 glass of water right now', 'done': false, 'pts': 15},
          {'title': '2-minute desk reset', 'done': false, 'pts': 20},
          {'title': 'Read or study for 10 mins', 'done': false, 'pts': 25},
        ],
        'reverseStreaks': [
          {
            'title': 'Doomscrolling in bed',
            'cleanSince': DateTime.now().toIso8601String(),
          },
        ],
      }, SetOptions(merge: true));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _nextPage() {
    if (_page < 3) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_page + 1) / 4,
                      backgroundColor: Colors.white12,
                      color: const Color(0xFF8B5CF6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _isLoading ? null : _finishOnboarding,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (idx) => setState(() => _page = idx),
                children: [
                  _buildStep(
                    emoji: '⚡',
                    title: 'Welcome to VibeCheck',
                    subtitle:
                        'Zero guilt. Micro-wins only. Build momentum with 2-minute habits and break bad ones with reverse streaks.',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🏷️', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 20),
                        const Text(
                          'What should the squad call you?',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Enter nickname (optional)',
                            filled: true,
                            fillColor: const Color(0xFF18181F),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 20),
                        const Text(
                          'Pick your current main quest',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        for (final vibe in ['Leveling Up', 'Locked In', 'Touch Grass', 'Detox Mode'])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              tileColor: _selectedVibe == vibe
                                  ? const Color(0xFF8B5CF6).withOpacity(0.25)
                                  : const Color(0xFF18181F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: _selectedVibe == vibe
                                      ? const Color(0xFF8B5CF6)
                                      : Colors.transparent,
                                ),
                              ),
                              title: Text(vibe, style: const TextStyle(fontWeight: FontWeight.w600)),
                              trailing: _selectedVibe == vibe
                                  ? const Icon(Icons.check_circle, color: Color(0xFF8B5CF6))
                                  : null,
                              onTap: () => setState(() => _selectedVibe = vibe),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _buildStep(
                    emoji: '🔔',
                    title: 'Hype Pings, Not Nagging',
                    subtitle:
                        'We only nudge you when your streak is on the line. Ready to claim your first +50 XP?',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _isLoading ? null : _nextPage,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _page == 3 ? 'Let’s Go (+50 XP)' : 'Continue',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({required String emoji, required String title, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MAIN DASHBOARD (HABITS, REVERSE STREAKS, LEADERBOARD, PRIVACY)
// ============================================================================
class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final JsonDocRef userDoc = FirebaseFirestore.instance.collection('users').doc(uid);

    return StreamBuilder<JsonDocSnap>(
      stream: userDoc.snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? {};
        final name = data['displayName'] ?? 'VibeSeeker';
        final points = (data['points'] ?? 0) as int;
        final streak = (data['streak'] ?? 1) as int;
        final isPublic = (data['isPublicOnLeaderboard'] ?? true) as bool;
        final habits = List<JsonMap>.from(data['microHabits'] ?? []);
        final reverseStreaks = List<JsonMap>.from(data['reverseStreaks'] ?? []);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yo, $name 👋', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  '🔥 $streak-day streak  •  ⚡ $points XP',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF10B981)),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Add Habit',
                onPressed: () => _showAddDialog(context, userDoc, habits, reverseStreaks),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _buildHomeTab(userDoc, points, habits, reverseStreaks),
              _buildLeaderboardTab(uid),
              _buildPrivacyTab(userDoc, name, isPublic, points),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.bolt), label: 'Today'),
              NavigationDestination(icon: Icon(Icons.leaderboard), label: 'Squad'),
              NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Privacy'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeTab(
    JsonDocRef userDoc,
    int points,
    List<JsonMap> habits,
    List<JsonMap> reverseStreaks,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('MICRO-HABITS', style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
        const SizedBox(height: 8),
        if (habits.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No micro-habits yet. Tap + at the top right to add one!'),
            ),
          ),
        for (int i = 0; i < habits.length; i++)
          Card(
            color: const Color(0xFF18181F),
            margin: const EdgeInsets.only(bottom: 10),
            child: CheckboxListTile(
              value: habits[i]['done'] == true,
              activeColor: const Color(0xFF10B981),
              title: Text(
                habits[i]['title'] ?? '',
                style: TextStyle(
                  decoration: habits[i]['done'] == true ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text('+${habits[i]['pts'] ?? 15} XP'),
              onChanged: (val) async {
                final updated = List<JsonMap>.from(habits);
                final wasDone = updated[i]['done'] == true;
                final pts = (updated[i]['pts'] ?? 15) as int;
                updated[i]['done'] = val ?? false;
                await userDoc.update({
                  'microHabits': updated,
                  'points': points + (!wasDone && val == true ? pts : (wasDone && val == false ? -pts : 0)),
                });
              },
            ),
          ),
        const SizedBox(height: 20),
        const Text('REVERSE STREAKS (BAD HABIT DETOX)',
            style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: Colors.white54)),
        const SizedBox(height: 8),
        for (int i = 0; i < reverseStreaks.length; i++)
          _buildReverseStreakCard(userDoc, reverseStreaks, i),
      ],
    );
  }

  Widget _buildReverseStreakCard(
    JsonDocRef userDoc,
    List<JsonMap> list,
    int index,
  ) {
    final item = list[index];
    final cleanSince = DateTime.tryParse(item['cleanSince'] ?? '') ?? DateTime.now();
    final diff = DateTime.now().difference(cleanSince);
    final label = diff.inDays > 0
        ? '${diff.inDays}d ${diff.inHours % 24}h clean'
        : '${diff.inHours}h ${diff.inMinutes % 60}m clean';

    return Card(
      color: const Color(0xFF18181F),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF8B5CF6),
          child: Icon(Icons.shield, color: Colors.white),
        ),
        title: Text(item['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Clean for $label', style: const TextStyle(color: Color(0xFF10B981))),
        trailing: TextButton(
          onPressed: () async {
            final updated = List<JsonMap>.from(list);
            updated[index]['cleanSince'] = DateTime.now().toIso8601String();
            await userDoc.update({'reverseStreaks': updated});
          },
          child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
        ),
      ),
    );
  }

  Widget _buildLeaderboardTab(String currentUid) {
    return StreamBuilder<JsonQuerySnap>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('isPublicOnLeaderboard', isEqualTo: true)
          .orderBy('points', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('No public squad members yet!'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final d = docs[index].data();
            final isMe = docs[index].id == currentUid;
            return Card(
              color: isMe ? const Color(0xFF8B5CF6).withOpacity(0.25) : const Color(0xFF18181F),
              child: ListTile(
                leading: CircleAvatar(child: Text('#${index + 1}')),
                title: Text('${d['displayName'] ?? 'User'}${isMe ? ' (You)' : ''}'),
                subtitle: Text(d['vibe'] ?? 'Leveling Up'),
                trailing: Text(
                  '${d['points'] ?? 0} XP',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPrivacyTab(
    JsonDocRef userDoc,
    String name,
    bool isPublic,
    int points,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF18181F),
          child: SwitchListTile(
            title: const Text('Show me on Weekly Leaderboard'),
            subtitle: const Text('Turn off to go Ghost Mode while keeping your streak private.'),
            value: isPublic,
            onChanged: (val) => userDoc.update({'isPublicOnLeaderboard': val}),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFF18181F),
          child: ListTile(
            leading: const Icon(Icons.emoji_events, color: Colors.amber),
            title: const Text('Current Badge'),
            subtitle: Text(points >= 200 ? '🔥 Momentum Master' : '🌱 First Spark'),
          ),
        ),
      ],
    );
  }

  void _showAddDialog(
    BuildContext context,
    JsonDocRef userDoc,
    List<JsonMap> habits,
    List<JsonMap> reverseStreaks,
  ) {
    final controller = TextEditingController();
    bool isReverse = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add New Tracker'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: isReverse ? 'Bad habit to quit...' : '2-minute micro-habit...',
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reverse Streak (Quit habit)'),
                value: isReverse,
                onChanged: (v) => setDialogState(() => isReverse = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                if (isReverse) {
                  final updated = List<JsonMap>.from(reverseStreaks)
                    ..add({'title': text, 'cleanSince': DateTime.now().toIso8601String()});
                  await userDoc.update({'reverseStreaks': updated});
                } else {
                  final updated = List<JsonMap>.from(habits)
                    ..add({'title': text, 'done': false, 'pts': 20});
                  await userDoc.update({'microHabits': updated});
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
