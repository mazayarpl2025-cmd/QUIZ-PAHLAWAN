import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/notification_service.dart';
import 'services/profile_service.dart';
import 'services/quiz_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  static const int pointsPerCorrectAnswer = 100;
  static final supabase = Supabase.instance.client;

  // App uses Firebase Auth
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static final ValueNotifier<int> score = ValueNotifier<int>(0);
  static final ValueNotifier<List<Map<String, dynamic>>> leaderboardUsers =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static StreamSubscription? _leaderboardSubscription;

  static void addPoints(int points) {
    if (points == 0) return;
    score.value += points;
  }

  static void reset() {
    score.value = 0;
  }

  static int get currentUserRank {
    final userId = _uid ?? '';
    final index = leaderboardUsers.value.indexWhere((p) => p['id'] == userId);
    if (index == -1) return leaderboardUsers.value.length;
    return index + 1;
  }

  // ============ LOAD ALL USERS FROM SUPABASE ============
  static Future<void> loadAllUsers() async {
    try {
      print('🔄 Loading leaderboard from Supabase...');
      
      // Gunakan kolom yang ada di tabel users
      final response = await supabase
          .from('users')
          .select('id, name, email, total_score, total_levels, total_achievements, avatarUrl')
          .order('total_score', ascending: false)
          .limit(100);

      print('📊 Found ${response.length} users in leaderboard');
      
      final users = response.map((userData) {
        final totalScore = (userData['total_score'] ?? 0) as num;
        final totalLevels = (userData['total_levels'] ?? 1) as num;
        final totalAchievements = (userData['total_achievements'] ?? 0) as num;
        
        return {
          'id': userData['id'],
          'name': userData['name'] ?? 'User',
          'score': totalScore.toInt(),
          'level': totalLevels.toInt(),
          'achievements': totalAchievements.toInt(),
          'avatarUrl': userData['avatarUrl'] ?? '',
          'email': userData['email'] ?? '',
        };
      }).toList();

      leaderboardUsers.value = users;
      print('✅ Leaderboard loaded: ${users.length} users');
      
    } catch (e) {
      print('❌ Error loading users from Supabase: $e');
      leaderboardUsers.value = [];
    }
  }

  // ============ LISTEN TO REAL-TIME UPDATES ============
  static void listenToLeaderboard() {
    _leaderboardSubscription?.cancel();

    if (_uid == null) return;

    _leaderboardSubscription = supabase
        .channel('public:users')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'users',
          callback: (payload) {
            if (kDebugMode) {
              print('🔄 Leaderboard update detected');
            }
            loadAllUsers();
          },
        )
        .subscribe() as StreamSubscription<dynamic>?;
  }

  // ============ UPDATE USER SCORE TO SUPABASE ============
  static Future<void> addPointsAndSync(int points) async {
    if (points == 0) return;

    score.value += points;

    final uid = _uid;
    if (uid == null) return;

    try {
      final quizLevel = QuizProgressService.totalLevels;
      final quizAchievements = QuizProgressService.totalAchievements;
      
      // Cek apakah user sudah ada di tabel
      final existingUser = await supabase
          .from('users')
          .select('id')
          .eq('id', uid)
          .maybeSingle();
      
      if (existingUser != null) {
        // Update user yang sudah ada
        await supabase.from('users').update({
          'totalScore': score.value,
          'total_score': score.value,
          'total_levels': quizLevel,
          'total_achievements': quizAchievements,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', uid);
      } else {
        // Insert user baru
        await supabase.from('users').insert({
          'id': uid,
          'name': ProfileService.userName.value,
          'email': ProfileService.userEmail.value,
          'total_score': score.value,
          'total_levels': quizLevel,
          'total_achievements': quizAchievements,
          'avatarUrl': '',
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      await ProfileService.addPoints(points);
      await loadAllUsers();

      print('✅ Score synced to Supabase: +$points, New total: ${score.value}');
    } catch (e) {
      print('Error syncing score to Supabase: $e');
      NotificationService.showError('Failed to save points: $e');
    }
  }

  // ============ LOAD USER SCORE FROM SUPABASE ============
  static Future<void> loadUserScore() async {
    final uid = _uid;
    if (uid == null) {
      score.value = 0;
      return;
    }

    try {
      final response = await supabase
          .from('users')
          .select('totalScore')
          .eq('id', uid)
          .maybeSingle();

      if (response != null && response['totalScore'] != null) {
        final userScore = (response['totalScore'] ?? 0) as num;
        score.value = userScore.toInt();
        print('✅ Loaded score: ${score.value}');
      } else {
        score.value = 0;
        print('⚠️ No score record found');
      }
    } catch (e) {
      print('Error loading score from Supabase: $e');
      score.value = 0;
    }
  }

  static Future<void> checkAndAwardCategoryBonus(String category) async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final progresses = QuizProgressService.progress.value
          .where((p) => p.category == category)
          .toList();

      bool allLevel2OrHigher = progresses.every((p) => p.level >= 2);

      if (allLevel2OrHigher) {
        final bonusKey = 'category_bonus_${category.toLowerCase()}_${uid}';
        final prefs = await SharedPreferences.getInstance();
        final alreadyAwarded = prefs.getBool(bonusKey) ?? false;

        if (!alreadyAwarded) {
          await addPointsAndSync(500);
          await prefs.setBool(bonusKey, true);
          NotificationService.showSuccess(
              '🎉 Category Master! +500 bonus points for mastering $category!');
        }
      }
    } catch (e) {
      print('Error checking category bonus: $e');
    }
  }

  static void dispose() {
    _leaderboardSubscription?.cancel();
    _leaderboardSubscription = null;
  }

  static Future<void> addScore(int points) async {
    await addPointsAndSync(points);
  }
}