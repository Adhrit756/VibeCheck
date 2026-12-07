import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../core/security/habit_encryption.dart';
import '../models/habit_model.dart';

class FirebaseHabitService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final HabitEncryptionService _crypto = HabitEncryptionService();

  String? get uid => _auth.currentUser?.uid;

  String get currentWeekId {
    final now = DateTime.now().toUtc();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return DateFormat('yyyy-MM-dd').format(monday);
  }

  Future<UserCredential> signInAnonymouslyIfNeeded() async {
    if (_auth.currentUser != null) {
      throw StateError('Already signed in');
    }
    return _auth.signInAnonymously();
  }

  Future<void> saveHabit(HabitItem habit) async {
    final userId = uid;
    if (userId == null) return;

    final storedTitle = habit.type == HabitType.reverse
        ? await _crypto.encryptSensitiveText(habit.title)
        : habit.title;

    await _db
        .collection('users')
        .doc(userId)
        .collection('habits')
        .doc(habit.id)
        .set({
      'type': habit.type.name,
      'title': storedTitle,
      'isEncrypted': habit.type == HabitType.reverse,
      'isCompletedToday': habit.isCompletedToday,
      'streakStartedAt': Timestamp.fromDate(habit.streakStartedAt),
      'slipUpCount': habit.slipUpCount,
      'priority': habit.priority,
    }, SetOptions(merge: true));
  }

  Future<void> syncWeeklyLeaderboard({
    required String handle,
    required int weeklyPoints,
    required int streakDays,
    required bool optIn,
  }) async {
    final userId = uid;
    if (userId == null) return;

    final entryRef = _db
        .collection('weekly_leaderboard')
        .doc(currentWeekId)
        .collection('entries')
        .doc(userId);

    if (!optIn) {
      await entryRef.delete();
      return;
    }

    await entryRef.set({
      'handle': handle,
      'weeklyPoints': weeklyPoints,
      'streakDays': streakDays,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
