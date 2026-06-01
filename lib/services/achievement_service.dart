import 'package:flutter/foundation.dart';
import 'achievement_model.dart';

// ---------------------------------------------------------------------------
// Player level formula: XP needed = level * level * 50
// Level 1  →    50 XP    (very easy)
// Level 5  →  1250 XP
// Level 10 →  5000 XP
// Level 20 → 20000 XP
// ---------------------------------------------------------------------------

class AchievementService {
  AchievementService._();

  // ── State ─────────────────────────────────────────────────────────────────

  static final ValueNotifier<int> totalXP = ValueNotifier(0);
  static final ValueNotifier<int> playerLevel = ValueNotifier(1);
  static final ValueNotifier<List<Achievement>> achievements =
      ValueNotifier(_buildAchievements());

  // ── XP & level helpers ────────────────────────────────────────────────────

  /// XP needed to reach [level] from scratch.
  static int xpForLevel(int level) => level * level * 50;

  /// XP needed just for the current level bracket.
  static int xpRequiredForCurrentLevel() => xpForLevel(playerLevel.value);

  /// XP into the current level bracket (0 … xpRequiredForCurrentLevel).
  static int xpInCurrentLevel() {
    int accumulated = 0;
    for (int l = 1; l < playerLevel.value; l++) {
      accumulated += xpForLevel(l);
    }
    return totalXP.value - accumulated;
  }

  static double levelProgress() {
    final needed = xpRequiredForCurrentLevel();
    if (needed == 0) return 1.0;
    return (xpInCurrentLevel() / needed).clamp(0.0, 1.0);
  }

  // ── Main entry point ─────────────────────────────────────────────────────

  /// Call this after any quiz level is completed.
  ///
  /// [quizId]          — unique identifier for the quiz/package
  /// [quizTitle]       — display name (for package achievement lookup)
  /// [levelCompleted]  — which level was just finished (1-based)
  /// [score]           — score earned on this level
  /// [totalLevelsInPackage] — how many levels the package has in total
  /// [completedLevelsInPackage] — set of level numbers completed in this package
  static List<Achievement> onLevelComplete({
    required String quizId,
    required String quizTitle,
    required int levelCompleted,
    required int score,
    required int totalLevelsInPackage,
    required Set<int> completedLevelsInPackage,
  }) {
    // 1. Award base XP for completing a level
    final int baseXP = 100 + (levelCompleted * 25);
    _addXP(baseXP);

    // 2. Figure out total levels ever completed across all quizzes
    //    (caller should pass the running total — see note below)
    final int totalLevelsCompleted = completedLevelsInPackage.length;
    // NOTE: in a real app you'd track this globally; here we use the param
    // as a stand-in. Replace with your QuizProgressService aggregate.

    // 3. Check if the whole package is done
    final bool packageComplete =
        completedLevelsInPackage.length >= totalLevelsInPackage;

    return _evaluateAchievements(
      totalLevelsCompleted: totalLevelsCompleted,
      completedPackageId: packageComplete ? quizId : null,
    );
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  static void _addXP(int amount) {
    totalXP.value += amount;
    _recalculateLevel();
  }

  static void _recalculateLevel() {
    int level = 1;
    int accumulated = 0;
    while (true) {
      accumulated += xpForLevel(level);
      if (totalXP.value < accumulated) break;
      level++;
    }
    if (playerLevel.value != level) {
      playerLevel.value = level;
      _evaluateAchievements(leveledUpTo: level);
    }
  }

  /// Checks every locked achievement and unlocks any that now qualify.
  /// Returns the newly unlocked ones so callers can show a toast/dialog.
  static List<Achievement> _evaluateAchievements({
    int? totalLevelsCompleted,
    String? completedPackageId,
    int? leveledUpTo,
  }) {
    final current = List<Achievement>.from(achievements.value);
    final List<Achievement> newlyUnlocked = [];

    for (int i = 0; i < current.length; i++) {
      final a = current[i];
      if (a.isUnlocked) continue;

      bool unlock = false;

      switch (a.type) {
        case AchievementType.levelClear:
          if (totalLevelsCompleted != null &&
              a.requiredTotalLevels != null &&
              totalLevelsCompleted >= a.requiredTotalLevels!) {
            unlock = true;
          }
          break;

        case AchievementType.packageMaster:
          if (completedPackageId != null &&
              a.requiredPackageId == completedPackageId) {
            unlock = true;
          }
          break;

        case AchievementType.levelUp:
          if (leveledUpTo != null &&
              a.requiredPlayerLevel != null &&
              leveledUpTo >= a.requiredPlayerLevel!) {
            unlock = true;
          }
          break;
      }

      if (unlock) {
        final unlocked = a.copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        );
        current[i] = unlocked;
        newlyUnlocked.add(unlocked);
        _addXP(a.xpReward); // bonus XP for unlocking
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      achievements.value = current;
    }

    return newlyUnlocked;
  }

  // ── Achievement definitions ───────────────────────────────────────────────

  static List<Achievement> _buildAchievements() => [
        // ── Level Clear ───────────────────────────────────────────────────
        Achievement(
          id: 'lc_first',
          title: 'Pemula Sejati',
          description: 'Selesaikan level pertamamu',
          type: AchievementType.levelClear,
          xpReward: 50,
          requiredTotalLevels: 1,
        ),
        Achievement(
          id: 'lc_5',
          title: 'Mulai Paham',
          description: 'Selesaikan 5 level',
          type: AchievementType.levelClear,
          xpReward: 100,
          requiredTotalLevels: 5,
        ),
        Achievement(
          id: 'lc_10',
          title: 'Rajin Belajar',
          description: 'Selesaikan 10 level',
          type: AchievementType.levelClear,
          xpReward: 150,
          requiredTotalLevels: 10,
        ),
        Achievement(
          id: 'lc_25',
          title: 'Pejuang Pengetahuan',
          description: 'Selesaikan 25 level',
          type: AchievementType.levelClear,
          xpReward: 250,
          requiredTotalLevels: 25,
        ),
        Achievement(
          id: 'lc_50',
          title: 'Ahli Quiz',
          description: 'Selesaikan 50 level',
          type: AchievementType.levelClear,
          xpReward: 500,
          requiredTotalLevels: 50,
        ),

        // ── Package Master ────────────────────────────────────────────────
        // Add one per quiz package in your app.
        // The `requiredPackageId` must match the quizId passed to onLevelComplete().
        Achievement(
          id: 'pkg_pahlawan_malang',
          title: 'Pahlawan Malang',
          description: 'Tamat semua level paket Pahlawan Malang',
          type: AchievementType.packageMaster,
          xpReward: 300,
          requiredPackageId: 'pahlawan_malang',
        ),
        Achievement(
          id: 'pkg_monumen_malang',
          title: 'Penjelajah Monumen',
          description: 'Tamat semua level paket Monumen Malang',
          type: AchievementType.packageMaster,
          xpReward: 300,
          requiredPackageId: 'monumen_malang',
        ),
        Achievement(
          id: 'pkg_kuliner_malang',
          title: 'Pencinta Kuliner',
          description: 'Tamat semua level paket Kuliner Malang',
          type: AchievementType.packageMaster,
          xpReward: 300,
          requiredPackageId: 'kuliner_malang',
        ),
        // ← tambahkan paket lainnya di sini dengan pola yang sama

        // ── Level Up ──────────────────────────────────────────────────────
        Achievement(
          id: 'lvl_2',
          title: 'Naik Kelas',
          description: 'Capai Level 2',
          type: AchievementType.levelUp,
          xpReward: 50,
          requiredPlayerLevel: 2,
        ),
        Achievement(
          id: 'lvl_5',
          title: 'Petualang',
          description: 'Capai Level 5',
          type: AchievementType.levelUp,
          xpReward: 200,
          requiredPlayerLevel: 5,
        ),
        Achievement(
          id: 'lvl_10',
          title: 'Pendaki Ulung',
          description: 'Capai Level 10',
          type: AchievementType.levelUp,
          xpReward: 500,
          requiredPlayerLevel: 10,
        ),
        Achievement(
          id: 'lvl_15',
          title: 'Legenda Lokal',
          description: 'Capai Level 15',
          type: AchievementType.levelUp,
          xpReward: 1000,
          requiredPlayerLevel: 15,
        ),
        Achievement(
          id: 'lvl_20',
          title: 'Master Malang',
          description: 'Capai Level 20 — semua paket harus ditamat!',
          type: AchievementType.levelUp,
          xpReward: 2000,
          requiredPlayerLevel: 20,
        ),
      ];
}
