import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'models/habit_model.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Uncomment once google-services.json & firebase_options.dart are configured:
  // await Firebase.initializeApp();
  runApp(const VibeCheckApp());
}

class VibeCheckApp extends StatefulWidget {
  const VibeCheckApp({super.key});

  @override
  State<VibeCheckApp> createState() => _VibeCheckAppState();
}

class _VibeCheckAppState extends State<VibeCheckApp> {
  bool _onboardingComplete = false;
  final List<HabitItem> _initialHabits = [];
  String _userHandle = 'VibeLegend_01';
  bool _leaderboardOptIn = true;

  void _completeOnboarding({
    required HabitItem firstHabit,
    required String handle,
    required bool leaderboardOptIn,
  }) {
    setState(() {
      _initialHabits.add(firstHabit);
      _userHandle = handle;
      _leaderboardOptIn = leaderboardOptIn;
      _onboardingComplete = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VibeCheck',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: _onboardingComplete
          ? DashboardScreen(
              initialHabits: _initialHabits,
              userHandle: _userHandle,
              initialLeaderboardOptIn: _leaderboardOptIn,
            )
          : OnboardingFlow(onFinished: _completeOnboarding),
    );
  }
}
