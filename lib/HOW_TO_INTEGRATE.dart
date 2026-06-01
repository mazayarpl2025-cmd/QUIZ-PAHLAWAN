// ============================================================
// HOW TO INTEGRATE — baca ini dulu sebelum copy-paste
// ============================================================
//
// FILES YANG DIBUAT:
//   achievement_model.dart   — class Achievement + enum AchievementType
//   achievement_service.dart — AchievementService (XP, level, unlock logic)
//   achievement_page.dart    — UI page (ganti yang lama)
//
// ── STEP 1: Taruh ketiga file di folder services/ atau lib/
//
// ── STEP 2: Panggil AchievementService.onLevelComplete() setiap kali
//    player selesai satu level quiz. Contoh di quiz_result_page.dart:
//
//   final newAchievements = AchievementService.onLevelComplete(
//     quizId: 'pahlawan_malang',        // ← ID paket, harus sama dengan
//                                       //   requiredPackageId di service
//     quizTitle: 'Pahlawan Malang',
//     levelCompleted: 3,               // level yang baru selesai
//     score: 850,
//     totalLevelsInPackage: 12,        // total level dalam paket ini
//     completedLevelsInPackage: {1, 2, 3}, // semua level yang sudah kelar
//   );
//
//   // Tampilkan notif kalau ada achievement baru
//   if (newAchievements.isNotEmpty && mounted) {
//     _showAchievementToast(context, newAchievements.first);
//   }
//
// ── STEP 3: Tambahkan paket baru di achievement_service.dart
//    Cari komentar "← tambahkan paket lainnya" dan ikuti polanya:
//
//   Achievement(
//     id: 'pkg_sejarah_malang',
//     title: 'Penikmat Sejarah',
//     description: 'Tamat semua level paket Sejarah Malang',
//     type: AchievementType.packageMaster,
//     xpReward: 300,
//     requiredPackageId: 'sejarah_malang', // ← sama dengan quizId di Step 2
//   ),
//
// ── STEP 4 (opsional): Simpan ke SharedPreferences supaya data tidak
//    hilang saat app ditutup.
//
//   Simpan: SharedPreferences.getInstance().then((p) {
//     p.setInt('totalXP', AchievementService.totalXP.value);
//     p.setStringList('unlockedIds',
//       AchievementService.achievements.value
//         .where((a) => a.isUnlocked)
//         .map((a) => a.id)
//         .toList());
//   });
//
//   Load saat startup:
//   SharedPreferences.getInstance().then((p) {
//     final xp = p.getInt('totalXP') ?? 0;
//     final ids = p.getStringList('unlockedIds') ?? [];
//     // Tambahkan method loadState() ke AchievementService untuk ini
//   });
//
// ── XP FORMULA (untuk referensi):
//   Level N butuh: N × N × 50 XP dari awal level tersebut
//   Level 1  →    50 XP
//   Level 5  →  1250 XP
//   Level 10 →  5000 XP
//   Level 20 → 20000 XP
// ============================================================

// Contoh toast sederhana untuk notifikasi achievement baru:
//
// void _showAchievementToast(BuildContext context, Achievement a) {
//   ScaffoldMessenger.of(context).showSnackBar(
//     SnackBar(
//       content: Row(
//         children: [
//           const Icon(Icons.emoji_events_rounded, color: Colors.amber),
//           const SizedBox(width: 10),
//           Text('Achievement: ${a.title}  +${a.xpReward} XP'),
//         ],
//       ),
//       backgroundColor: Theme.of(context).colorScheme.primary,
//       duration: const Duration(seconds: 3),
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//     ),
//   );
// }
