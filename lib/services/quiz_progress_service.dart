import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuizProgress {
  final String id;
  final String title;
  final String category;
  int level;
  bool achievementUnlocked;
  Set<int> completedLevels;
  int timesCompleted;
  int totalScore;

  QuizProgress({
    required this.id,
    required this.title,
    required this.category,
    this.level = 1,
    this.achievementUnlocked = false,
    Set<int>? completedLevels,
    this.timesCompleted = 0,
    this.totalScore = 0,
  }) : completedLevels = completedLevels ?? {};

  QuizProgress copyWith({
    int? level,
    bool? achievementUnlocked,
    Set<int>? completedLevels,
    int? timesCompleted,
    int? totalScore,
  }) {
    return QuizProgress(
      id: id,
      title: title,
      category: category,
      level: level ?? this.level,
      achievementUnlocked: achievementUnlocked ?? this.achievementUnlocked,
      completedLevels: completedLevels ?? this.completedLevels,
      timesCompleted: timesCompleted ?? this.timesCompleted,
      totalScore: totalScore ?? this.totalScore,
    );
  }
}

class QuizProgressService {
  static final ValueNotifier<List<QuizProgress>> progress =
      ValueNotifier<List<QuizProgress>>([]);

  static const int maxLevelPerQuiz = 3;

  static SupabaseClient get _sb => Supabase.instance.client;
  // Uses Firebase UID stored in Supabase users table
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static int getRequiredCompletionsForLevel(int currentLevel) {
    return currentLevel;
  }

  static void initialize() {
    progress.value = [
      QuizProgress(id: 'pahlawan_hamid_rusdi',       title: 'Hamid Rusdi',         category: 'Pahlawan'),
      QuizProgress(id: 'pahlawan_kh_masjkur',        title: 'K.H Masjkur',         category: 'Pahlawan'),
      QuizProgress(id: 'pahlawan_abdul_manan_wijaya',title: 'Abdul Manan Wijaya',   category: 'Pahlawan'),
      QuizProgress(id: 'pahlawan_abdul_gani',        title: 'Abdul Gani',           category: 'Pahlawan'),
      QuizProgress(id: 'monumen_patung_hamid_rusdi', title: 'Patung Hamid Rusdi',   category: 'Monumen'),
      QuizProgress(id: 'monumen_tugu_malang',        title: 'Tugu Malang',          category: 'Monumen'),
      QuizProgress(id: 'monumen_pesawat_mig21',      title: 'Pesawat Mig-21',       category: 'Monumen'),
      QuizProgress(id: 'monumen_juang45',            title: 'Monumen Juang 45',     category: 'Monumen'),
    ];
  }

  // ── Save progress to Supabase ─────────────────────────────────────────────
  static Future<void> saveProgressToSupabase() async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final progressData = progress.value.map((p) => {
        'id': p.id,
        'title': p.title,
        'category': p.category,
        'level': p.level,
        'achievementUnlocked': p.achievementUnlocked,
        'completedLevels': p.completedLevels.toList(),
        'timesCompleted': p.timesCompleted,
        'totalScore': p.totalScore,
      }).toList();

      await _sb.from('users').update({
        'quizProgress': progressData,
        'updated_at':   DateTime.now().toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Error saving progress: $e');
    }
  }

  // ── Load progress from Supabase ───────────────────────────────────────────
  static Future<void> loadProgressFromFirestore() async {
    final uid = _uid;
    if (uid == null) {
      initialize();
      return;
    }

    try {
      final row = await _sb
          .from('users')
          .select('quizProgress')
          .eq('id', uid)
          .maybeSingle();

      final savedData = row?['quizProgress'] as List<dynamic>?;

      if (savedData != null && savedData.isNotEmpty) {
        progress.value = savedData.map((item) => QuizProgress(
          id:                   item['id'],
          title:                item['title'],
          category:             item['category'],
          level:                _coerceLevel(item['level']),
          achievementUnlocked:  item['achievementUnlocked'] ?? false,
          completedLevels:      Set<int>.from(item['completedLevels'] ?? [])
              .where((l) => l >= 1 && l <= maxLevelPerQuiz).toSet(),
          timesCompleted:       item['timesCompleted'] ?? 0,
          totalScore:           item['totalScore'] ?? 0,
        )).toList();
        return;
      }
    } catch (e) {
      debugPrint('Error loading progress: $e');
    }

    initialize();
    await saveProgressToSupabase();
  }

  // ── Update progress after quiz ────────────────────────────────────────────
  static Future<void> updateProgress(String id, int score, int totalQuestions,
      {int bonusPoints = 0}) async {
    final index = progress.value.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final current = progress.value[index];
    final normalizedCurrentLevel =
        (current.level >= 1 && current.level <= maxLevelPerQuiz) ? current.level : 1;
    final percentage = (score * 100 / totalQuestions).round();
    final isPerfect = percentage == 100;

    int newLevel = normalizedCurrentLevel;
    bool newAchievement = current.achievementUnlocked;
    Set<int> newCompletedLevels = current.completedLevels
        .where((l) => l >= 1 && l <= maxLevelPerQuiz).toSet();
    int newTimesCompleted = current.timesCompleted;
    int newTotalScore = current.totalScore + (score * 100) + bonusPoints;

    if (isPerfect) {
      newTimesCompleted++;
      final requiredCompletions = getRequiredCompletionsForLevel(normalizedCurrentLevel);
      if (newTimesCompleted >= requiredCompletions) {
        if (normalizedCurrentLevel >= maxLevelPerQuiz) {
          newLevel = 1;
          newTimesCompleted = 0;
          newCompletedLevels = <int>{};
        } else {
          newLevel = normalizedCurrentLevel + 1;
        }
      }
      if (!newCompletedLevels.contains(normalizedCurrentLevel)) {
        newCompletedLevels.add(normalizedCurrentLevel);
      }
      if (newLevel >= 3 && !current.achievementUnlocked) {
        newAchievement = true;
      }
    }

    if (newLevel != current.level ||
        newAchievement != current.achievementUnlocked ||
        newCompletedLevels.length != current.completedLevels.length ||
        newTimesCompleted != current.timesCompleted) {
      final updated = current.copyWith(
        level:               newLevel,
        achievementUnlocked: newAchievement,
        completedLevels:     newCompletedLevels,
        timesCompleted:      newTimesCompleted,
        totalScore:          newTotalScore,
      );
      final newList = List<QuizProgress>.from(progress.value);
      newList[index] = updated;
      progress.value = newList;

      // Sync totals to Supabase
      final uid = _uid;
      if (uid != null) {
        try {
          await _sb.from('users').update({
            'total_levels':       totalLevels,
            'total_achievements': totalAchievements,
            'updated_at':         DateTime.now().toIso8601String(),
          }).eq('id', uid);
        } catch (e) {
          debugPrint('Error updating stats: $e');
        }
      }

      await saveProgressToSupabase();
    }
  }

  // ── Reset all progress ────────────────────────────────────────────────────
  static Future<void> forceResetAllProgress() async {
    initialize();

    final uid = _uid;
    if (uid != null) {
      try {
        await _sb.from('users').update({
          'totalScore':         0,
          'total_levels':       1,
          'total_achievements': 0,
          'quizProgress':       [],
          'updated_at':         DateTime.now().toIso8601String(),
        }).eq('id', uid);
      } catch (e) {
        debugPrint('Error resetting stats: $e');
      }
    }

    Get.snackbar('Progress Reset', 'Semua progress telah direset ke Level 1',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white);
  }

  // ── Reset a single quiz ───────────────────────────────────────────────────
  static Future<void> resetQuiz(String id) async {
    final index = progress.value.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final current = progress.value[index];
    final updated = QuizProgress(id: current.id, title: current.title, category: current.category);
    final newList = List<QuizProgress>.from(progress.value);
    newList[index] = updated;
    progress.value = newList;

    await saveProgressToSupabase();

    Get.snackbar('Quiz Reset', '${updated.title} has been reset to Level 1',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  static int _coerceLevel(dynamic value) {
    final intLevel = (value is int)
        ? value
        : (value is double)
            ? value.round()
            : int.tryParse(value?.toString() ?? '') ?? 1;
    if (intLevel < 1 || intLevel > maxLevelPerQuiz) return 1;
    return intLevel;
  }

  static QuizProgress? getProgress(String id) {
    try {
      return progress.value.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static int get totalLevels {
    if (progress.value.isEmpty) return 1;
    return progress.value.map((p) => p.level).reduce((a, b) => a > b ? a : b);
  }

  static int get totalAchievements {
    return progress.value.where((p) => p.achievementUnlocked).length;
  }

  static void reset() {
    progress.value = progress.value
        .map((p) => QuizProgress(id: p.id, title: p.title, category: p.category))
        .toList();
  }

  static Future<void> saveProgressToFirestore() async { await saveProgressToSupabase(); }

  static Future<void> loadProgressFromSupabase() async { await loadProgressFromFirestore(); }
}
