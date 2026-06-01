import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  static SupabaseClient get _sb => Supabase.instance.client;
  // Firebase Auth for identity
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  static get _firebaseUser => FirebaseAuth.instance.currentUser;

  static final ValueNotifier<String> userName =
      ValueNotifier<String>('Loading...');
  static final ValueNotifier<String> userEmail = ValueNotifier<String>('');
  static final ValueNotifier<String> userBirthDate = ValueNotifier<String>('');
  static final ValueNotifier<String> userId = ValueNotifier<String>('');
  static final ValueNotifier<String> userPhotoUrl = ValueNotifier<String>('');
  static final ValueNotifier<int> userScore = ValueNotifier<int>(0);
  static final ValueNotifier<int> userStreak = ValueNotifier<int>(0);
  static final ValueNotifier<int> userRank = ValueNotifier<int>(0);
  static final ValueNotifier<bool> isLoggedIn = ValueNotifier<bool>(false);

  // ── Load user data from Supabase ──────────────────────────────────────────
  static Future<void> loadUserData() async {
    final uid = _uid;
    if (uid == null) {
      isLoggedIn.value = false;
      return;
    }

    isLoggedIn.value = true;
    userId.value = uid;

    try {
      final row = await _sb.from('users').select().eq('id', uid).maybeSingle();

      if (row != null) {
        userName.value = row['name'] ?? _firebaseUser?.displayName ?? 'User';
        userEmail.value = row['email'] ?? _firebaseUser?.email ?? '';
        userBirthDate.value = row['birthDate'] ?? '';
        userScore.value = row['totalScore'] ?? 0;
        userPhotoUrl.value = row['avatarUrl'] ?? _firebaseUser?.photoURL ?? '';
        userStreak.value = row['streak'] ?? 0;
        userRank.value = row['rank'] ?? 0;

        await _updateStreak(uid, row);
      } else {
        // Create row in Supabase for new user
        await _sb.from('users').insert({
          'id': uid,
          'name': _firebaseUser?.displayName ?? 'User',
          'email': _firebaseUser?.email ?? '',
          'avatarUrl': _firebaseUser?.photoURL ?? '',
          'birthDate': '',
          'totalScore': 0,
          'lastScore': 0,
          'total_levels': 1,
          'total_achievements': 0,
          'rank': 0,
          'streak': 1,
          'lastLogin': DateTime.now().toIso8601String(),
          'created_at': DateTime.now().toIso8601String(),
        });
        userName.value = _firebaseUser?.displayName ?? 'User';
        userEmail.value = _firebaseUser?.email ?? '';
        userPhotoUrl.value = _firebaseUser?.photoURL ?? '';
        userScore.value = 0;
        userStreak.value = 1;
        userRank.value = 0;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', userName.value);
      await prefs.setString('user_email', userEmail.value);
      await prefs.setString('user_uid', uid);
      await prefs.setString('user_photo', userPhotoUrl.value);
      await prefs.setInt('user_score', userScore.value);
      await prefs.setInt('user_streak', userStreak.value);
    } catch (e) {
      debugPrint('Error loading user data: $e');
      final prefs = await SharedPreferences.getInstance();
      userName.value = prefs.getString('user_name') ?? 'User';
      userEmail.value = prefs.getString('user_email') ?? '';
      userId.value = prefs.getString('user_uid') ?? '';
      userScore.value = prefs.getInt('user_score') ?? 0;
      userPhotoUrl.value = prefs.getString('user_photo') ?? '';
      userStreak.value = prefs.getInt('user_streak') ?? 0;
    }
  }

  // ── Update streak ─────────────────────────────────────────────────────────
  static Future<void> _updateStreak(
      String uid, Map<String, dynamic> data) async {
    final lastLoginStr = data['lastLogin'] as String?;
    final today = DateTime.now();
    int streak = data['streak'] ?? 0;

    if (lastLoginStr != null) {
      final lastLogin = DateTime.parse(lastLoginStr);
      final difference = today.difference(lastLogin).inDays;
      if (difference == 1) {
        streak += 1;
      } else if (difference > 1) {
        streak = 1;
      }
    } else {
      streak = 1;
    }

    userStreak.value = streak;
    try {
      await _sb.from('users').update({
        'streak': streak,
        'lastLogin': today.toIso8601String(),
        'updated_at': today.toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Error updating streak: $e');
    }
  }

  // ── Update profile ────────────────────────────────────────────────────────
  static Future<void> update({
    String? name,
    String? email,
    String? birthDate,
    int? score,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    if (name != null) userName.value = name;
    if (email != null) userEmail.value = email;
    if (birthDate != null) userBirthDate.value = birthDate;
    if (score != null) userScore.value = score;

    try {
      final Map<String, dynamic> updateData = {};
      if (name != null) updateData['name'] = name;
      if (email != null) updateData['email'] = email;
      if (birthDate != null) updateData['birthDate'] = birthDate;
      if (score != null) updateData['totalScore'] = score;
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await _sb.from('users').update(updateData).eq('id', uid);

      final prefs = await SharedPreferences.getInstance();
      if (name != null) await prefs.setString('user_name', name);
      if (email != null) await prefs.setString('user_email', email);
      if (score != null) await prefs.setInt('user_score', score);
    } catch (e) {
      debugPrint('Error updating user data: $e');
    }
  }

  // ── Add points ────────────────────────────────────────────────────────────
  static Future<void> addPoints(int points) async {
    final uid = _uid;
    if (uid == null) return;

    final newScore = userScore.value + points;
    userScore.value = newScore;

    try {
      await _sb.from('users').update({
        'lastScore': userScore.value,
        'totalScore': newScore,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Error updating score: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_score', newScore);
  }

  // ── Update stats ──────────────────────────────────────────────────────────
  static Future<void> updateStats(
      {int? totalLevels, int? totalAchievements}) async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final Map<String, dynamic> data = {};
      if (totalLevels != null) data['total_levels'] = totalLevels;
      if (totalAchievements != null)
        data['total_achievements'] = totalAchievements;
      data['updated_at'] = DateTime.now().toIso8601String();
      if (data.isNotEmpty) {
        await _sb.from('users').update(data).eq('id', uid);
      }
    } catch (e) {
      debugPrint('Error updating stats: $e');
    }
  }

  // ── Add quiz history ──────────────────────────────────────────────────────
  static Future<void> addQuizHistory({
    required String quizId,
    required String quizTitle,
    required int score,
    required int totalQuestions,
    required int correctAnswers,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    try {
      await _sb.from('quiz_history').insert({
        'user_id': uid,
        'quiz_id': quizId,
        'quiz_title': quizTitle,
        'score': score,
        'total_questions': totalQuestions,
        'correct_answers': correctAnswers,
        'completed_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error saving quiz history: $e');
    }
  }

  // ── Fetch quiz history ────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> fetchQuizHistory() async {
    final uid = _uid;
    if (uid == null) return [];

    try {
      final data = await _sb
          .from('quiz_history')
          .select()
          .eq('user_id', uid)
          .order('completed_at', ascending: false)
          .limit(50);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('Error fetching quiz history: $e');
      return [];
    }
  }

  // ── Fetch score ───────────────────────────────────────────────────────────
  static Future<int> fetchUserScore() async {
    final uid = _uid;
    if (uid == null) return 0;

    try {
      final row = await _sb
          .from('users')
          .select('totalScore')
          .eq('id', uid)
          .maybeSingle();
      final score = (row?['totalScore'] ?? 0) as int;
      userScore.value = score;
      return score;
    } catch (e) {
      debugPrint('Error fetching score: $e');
      return userScore.value;
    }
  }

  // ── Clear on logout ───────────────────────────────────────────────────────
  static Future<void> clearUserData() async {
    userName.value = 'Loading...';
    userEmail.value = '';
    userBirthDate.value = '';
    userId.value = '';
    userScore.value = 0;
    userPhotoUrl.value = '';
    userStreak.value = 0;
    userRank.value = 0;
    isLoggedIn.value = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_uid');
    await prefs.remove('user_score');
    await prefs.remove('user_photo');
    await prefs.remove('user_streak');
  }
}
