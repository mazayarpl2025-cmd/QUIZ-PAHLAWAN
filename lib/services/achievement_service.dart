import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'achievement_model.dart';
import 'notification_service.dart';

class AchievementService {
  AchievementService._();
  
  static final supabase = Supabase.instance.client;

  // ── State ─────────────────────────────────────────────────────────────────
  static final ValueNotifier<int> totalXP = ValueNotifier(0);
  static final ValueNotifier<int> playerLevel = ValueNotifier(1);
  static final ValueNotifier<List<Achievement>> achievements =
      ValueNotifier(_buildAchievements());
  
  // Track total levels completed across all quizzes
  static int _totalLevelsCompleted = 0;
  static Set<String> _completedPackages = {};

  // ── LOAD FROM SUPABASE (tabel users) ─────────────────────────────────────
  static Future<void> loadFromSupabase() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        print('⚠️ No user logged in, achievement not loaded');
        return;
      }
      
      print('🔄 Loading achievement data for user: ${user.id}');
      
      final response = await supabase
          .from('users')
          .select('total_xp, player_level, total_levels_completed, unlocked_achievements')
          .eq('id', user.id)
          .maybeSingle();
      
      if (response != null) {
        totalXP.value = response['total_xp'] ?? 0;
        playerLevel.value = response['player_level'] ?? 1;
        _totalLevelsCompleted = response['total_levels_completed'] ?? 0;
        
        final unlockedIds = List<String>.from(response['unlocked_achievements'] ?? []);
        
        final currentAchievements = List<Achievement>.from(achievements.value);
        for (int i = 0; i < currentAchievements.length; i++) {
          if (unlockedIds.contains(currentAchievements[i].id)) {
            currentAchievements[i] = currentAchievements[i].copyWith(
              isUnlocked: true,
              unlockedAt: DateTime.now(),
            );
          }
        }
        achievements.value = currentAchievements;
        
        print('✅ Achievement loaded: XP=${totalXP.value}, Level=${playerLevel.value}, Unlocked=${unlockedIds.length}');
      } else {
        await _saveToSupabase();
        print('✅ New achievement record created');
      }
      
      _recalculateLevel();
      
    } catch (e) {
      print('❌ Error loading achievement: $e');
    }
  }
  
  // ── SAVE TO SUPABASE ───────────────────────────────────────────────────────
  static Future<void> _saveToSupabase() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      
      final unlockedIds = achievements.value
          .where((a) => a.isUnlocked)
          .map((a) => a.id)
          .toList();
      
      await supabase.from('users').update({
        'total_xp': totalXP.value,
        'player_level': playerLevel.value,
        'total_levels_completed': _totalLevelsCompleted,
        'unlocked_achievements': unlockedIds,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);
      
      print('💾 Achievement saved to Supabase');
    } catch (e) {
      print('❌ Error saving achievement: $e');
    }
  }

  // ── XP & level helpers ────────────────────────────────────────────────────
  static int xpForLevel(int level) => level * level * 50;
  static int xpRequiredForCurrentLevel() => xpForLevel(playerLevel.value);
  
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
  static Future<void> onLevelComplete({
    required String quizId,
    required String quizTitle,
    required int levelCompleted,
    required int score,
    required int totalLevelsInPackage,
    required Set<int> completedLevelsInPackage,
  }) async {
    final int baseXP = 100 + (levelCompleted * 25);
    await _addXP(baseXP);
    
    print('🎯 Achievement: Level $levelCompleted completed! +$baseXP XP');
    
    _totalLevelsCompleted++;
    
    final bool packageComplete = completedLevelsInPackage.length >= totalLevelsInPackage;
    String? completedPackageId;
    if (packageComplete) {
      completedPackageId = quizId;
      _completedPackages.add(quizId);
      print('🎯 Achievement: Package "$quizTitle" completed!');
    }
    
    await _evaluateAchievements(
      totalLevelsCompleted: _totalLevelsCompleted,
      completedPackageId: completedPackageId,
      leveledUpTo: playerLevel.value,
    );
  }

  static Future<void> _addXP(int amount) async {
    totalXP.value += amount;
    await _recalculateLevel();
    await _saveToSupabase();
  }

  static Future<void> _recalculateLevel() async {
    int newLevel = 1;
    int accumulated = 0;
    while (true) {
      accumulated += xpForLevel(newLevel);
      if (totalXP.value < accumulated) break;
      newLevel++;
    }
    
    if (playerLevel.value != newLevel) {
      final oldLevel = playerLevel.value;
      playerLevel.value = newLevel;
      print('🎯 Achievement: Level UP! $oldLevel → $newLevel');
      
      NotificationService.showSuccess(
        '🎉 Selamat! Level Anda naik ke $newLevel!',
        duration: const Duration(seconds: 3),
      );
      
      await _evaluateAchievements(leveledUpTo: newLevel);
      await _saveToSupabase();
    }
  }

  static Future<void> _evaluateAchievements({
    int? totalLevelsCompleted,
    String? completedPackageId,
    int? leveledUpTo,
  }) async {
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
            print('🎯 Achievement UNLOCKED: ${a.title} (${totalLevelsCompleted}/${a.requiredTotalLevels} levels)');
          }
          break;

        case AchievementType.packageMaster:
          if (completedPackageId != null &&
              a.requiredPackageId == completedPackageId) {
            unlock = true;
            print('🎯 Achievement UNLOCKED: ${a.title} (Package completed)');
          }
          break;

        case AchievementType.levelUp:
          if (leveledUpTo != null &&
              a.requiredPlayerLevel != null &&
              leveledUpTo >= a.requiredPlayerLevel!) {
            unlock = true;
            print('🎯 Achievement UNLOCKED: ${a.title} (Level $leveledUpTo reached)');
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
        
        await _addXP(a.xpReward);
        print('🎯 Achievement: +${a.xpReward} XP bonus for "${a.title}"');
        
        _showAchievementNotification(unlocked);
      }
    }

    if (newlyUnlocked.isNotEmpty) {
      achievements.value = current;
      await _saveToSupabase();
    }
  }
  
  static void _showAchievementNotification(Achievement achievement) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
            const SizedBox(width: 10),
            const Text(
              'Achievement Unlocked!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              achievement.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '+${achievement.xpReward} XP',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Awesome!'),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  }
  
  // ── RESET PROGRESS ────────────────────────────────────────────────────────
  static Future<void> resetProgress() async {
    totalXP.value = 0;
    playerLevel.value = 1;
    _totalLevelsCompleted = 0;
    _completedPackages.clear();
    achievements.value = _buildAchievements();
    await _saveToSupabase();
    print('🎯 Achievement progress reset');
  }
  
  // ── Achievement definitions ───────────────────────────────────────────────
  static List<Achievement> _buildAchievements() => [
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
        Achievement(
          id: 'pkg_pahlawan_malang',
          title: 'Pahlawan Malang',
          description: 'Tamat semua level paket Pahlawan Malang',
          type: AchievementType.packageMaster,
          xpReward: 300,
          requiredPackageId: 'pkg_pahlawan',
        ),
        Achievement(
          id: 'pkg_monumen_malang',
          title: 'Penjelajah Monumen',
          description: 'Tamat semua level paket Monumen Malang',
          type: AchievementType.packageMaster,
          xpReward: 300,
          requiredPackageId: 'pkg_monumen',
        ),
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
          description: 'Capai Level 20',
          type: AchievementType.levelUp,
          xpReward: 2000,
          requiredPlayerLevel: 20,
        ),
      ];
}