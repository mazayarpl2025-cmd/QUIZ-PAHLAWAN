import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/notification_service.dart';
import 'services/profile_service.dart';
import 'services/quiz_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  static const int pointsPerCorrectAnswer = 100;

  static final ValueNotifier<int> score = ValueNotifier<int>(0);
  static final ValueNotifier<List<Map<String, dynamic>>> leaderboardUsers =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static RealtimeChannel? _leaderboardChannel;

  // Firebase Auth for identity, Supabase for data
  static SupabaseClient get _sb => Supabase.instance.client;
  static String? get _uid => Supabase.instance.client.auth.currentUser?.id;

  // ─── Points (local only) ──────────────────────────────────────────────────

  static void addPoints(int points) {
    if (points == 0) return;
    score.value += points;
  }

  static void reset() {
    score.value = 0;
  }

  // ─── Rank ─────────────────────────────────────────────────────────────────

  static int get currentUserRank {
    final uid = _uid ?? '';
    final index = leaderboardUsers.value.indexWhere((p) => p['uid'] == uid);
    if (index == -1) return leaderboardUsers.value.length;
    return index + 1;
  }

  // ─── Load leaderboard (one-time) ─────────────────────────────────────────

  static Future<void> loadAllUsers() async {
    try {
      if (_uid == null) {
        leaderboardUsers.value = [];
        return;
      }

      final data = await _sb
          .from('users')
          .select('id, name, totalScore, total_levels, total_achievements, avatarUrl, email')
          .order('totalScore', ascending: false)
          .limit(100);

      leaderboardUsers.value = (data as List).map((row) {
        return {
          'uid':          row['id'] ?? '',
          'name':         row['name'] ?? 'User',
          'score':        (row['totalScore'] ?? 0) as int,
          'level':        (row['total_levels'] ?? 1) as int,
          'achievements': (row['total_achievements'] ?? 0) as int,
          'avatarUrl':    row['avatarUrl'] ?? '',
          'email':        row['email'] ?? '',
        };
      }).toList();

      debugPrint('✅ Leaderboard loaded: ${leaderboardUsers.value.length} users');
    } catch (e) {
      debugPrint('❌ Error loading leaderboard: $e');
      leaderboardUsers.value = [];
    }
  }

  // ─── Live leaderboard via Supabase Realtime ───────────────────────────────

  static void listenToLeaderboard() {
    _leaderboardChannel?.unsubscribe();

    if (_uid == null) return;

    _leaderboardChannel = _sb
        .channel('public:users')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'users',
          callback: (_) => loadAllUsers(),
        )
        .subscribe();
  }

  // ─── Sync score to Supabase ───────────────────────────────────────────────

  static Future<void> addPointsAndSync(int points) async {
    if (points == 0) return;

    score.value += points;

    final uid = _uid;
    if (uid == null) return;

    try {
      final row = await _sb
          .from('users')
          .select('totalScore')
          .eq('id', uid)
          .maybeSingle();

      final currentScore = (row?['totalScore'] ?? 0) as int;
      final newScore = currentScore + points;
      final quizLevel = QuizProgressService.totalLevels;

      await _sb.from('users').update({
        'totalScore':         newScore,
        'total_levels':       quizLevel,
        'total_achievements': QuizProgressService.totalAchievements,
        'updated_at':         DateTime.now().toIso8601String(),
      }).eq('id', uid);

      score.value = newScore;

      await ProfileService.addPoints(points);
      await loadAllUsers();

      debugPrint('✅ Score synced: +$points → total $newScore, level $quizLevel');
    } catch (e) {
      debugPrint('❌ Error syncing score: $e');
      NotificationService.showError('Failed to save points: $e');
    }
  }

  // ─── Load current user score ──────────────────────────────────────────────

  static Future<void> loadUserScore() async {
    final uid = _uid;
    if (uid == null) {
      score.value = 0;
      return;
    }

    final supabaseUser = Supabase.instance.client.auth.currentUser;

    try {
      final row = await _sb
          .from('users')
          .select('totalScore')
          .eq('id', uid)
          .maybeSingle();

      if (row != null) {
        score.value = (row['totalScore'] ?? 0) as int;
        debugPrint('✅ Loaded score: ${score.value}');
      } else {
        // First login — create row in Supabase using Firebase UID
        await _sb.from('users').insert({
          'id':                 uid,
          'name':               supabaseUser!.userMetadata?['full_name'] ?? supabaseUser.email?.split('@')[0] ?? 'User',
          'email':              supabaseUser.email ?? '',
          'totalScore':         0,
          'total_levels':       1,
          'total_achievements': 0,
          'created_at':         DateTime.now().toIso8601String(),
          'lastLogin':          DateTime.now().toIso8601String(),
        });
        score.value = 0;
        debugPrint('✅ New user row created in Supabase for $uid');
      }
    } catch (e) {
      debugPrint('❌ Error loading score: $e');
      score.value = 0;
    }
  }

  // ─── Category bonus ───────────────────────────────────────────────────────

  static Future<void> checkAndAwardCategoryBonus(String category) async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final progresses = QuizProgressService.progress.value
          .where((p) => p.category == category)
          .toList();

      final allLevel2OrHigher = progresses.every((p) => p.level >= 2);

      if (allLevel2OrHigher) {
        final bonusKey = 'category_bonus_${category.toLowerCase()}_$uid';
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
      debugPrint('❌ Error checking category bonus: $e');
    }
  }

  // ─── Cleanup ──────────────────────────────────────────────────────────────

  static void dispose() {
    _leaderboardChannel?.unsubscribe();
    _leaderboardChannel = null;
  }

  static Future<void> addScore(int i) async {}
}
