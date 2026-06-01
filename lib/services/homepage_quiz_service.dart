// lib/services/homepage_quiz_service.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/homepage_quiz_package.dart';

class HomepageQuizService {
  static final supabase = Supabase.instance.client;

  static final ValueNotifier<List<HomepageQuizPackage>> packages =
      ValueNotifier<List<HomepageQuizPackage>>([]);

  static Future<void> loadPackages() async {
    try {
      print('🔄 Loading packages...');

      // 1 query: ambil semua package aktif
      final packagesResponse = await supabase
          .from('packages')
          .select('*')
          .eq('is_active', true);

      if (packagesResponse.isEmpty) {
        packages.value = [];
        return;
      }

      final packageIds = packagesResponse.map((p) => p['id']).toList();

      // 1 query: ambil SEMUA quiz aktif dari semua package sekaligus
      final quizzesResponse = await supabase
          .from('quizzes')
          .select('id, package_id, image_url, levels')
          .eq('is_active', true)
          .inFilter('package_id', packageIds);

      // Group quiz by package_id di Dart (no extra queries)
      final Map<String, List<Map<String, dynamic>>> quizByPackage = {};
      for (var quiz in quizzesResponse) {
        final pkgId = quiz['package_id'] as String;
        quizByPackage.putIfAbsent(pkgId, () => []).add(quiz);
      }

      final List<HomepageQuizPackage> loadedPackages = [];

      for (var pkg in packagesResponse) {
        final pkgId = pkg['id'] as String;
        final quizzes = quizByPackage[pkgId] ?? [];
        final quizCount = quizzes.length;

        if (quizCount == 0) {
          print('⏭️ Skipping ${pkg['title']} - no active quizzes');
          continue;
        }

        int totalLevels = 0;
        for (var quiz in quizzes) {
          final levels = quiz['levels'] as Map<String, dynamic>?;
          if (levels != null) totalLevels += levels.length;
        }

        // Ambil image: dari package dulu, fallback ke quiz pertama
        String imageUrl = pkg['image_url'] ?? '';
        if (imageUrl.isEmpty) {
          imageUrl = quizzes.first['image_url'] ?? '';
        }

        loadedPackages.add(HomepageQuizPackage(
          id: pkgId,
          title: pkg['title'] ?? 'Paket Quiz',
          description: pkg['description'] ?? 'Pelajari lebih lanjut',
          imagePath: imageUrl,
          imageUrl: imageUrl,
          category: pkg['category'] ?? 'pahlawan',
          isActive: pkg['is_active'] ?? true,
          sortOrder: 0,
          quizCount: quizCount,
          totalLevels: totalLevels,
        ));

        print('✅ ${pkg['title']} - $quizCount quizzes, $totalLevels levels');
      }

      packages.value = loadedPackages;
      print('✅ Loaded ${loadedPackages.length} packages');
    } catch (e) {
      print('❌ Error: $e');
      packages.value = [];
    }
  }

  static Future<List<Map<String, dynamic>>> getQuizzesInPackage(
      String packageId) async {
    try {
      return await supabase
          .from('quizzes')
          .select('*')
          .eq('package_id', packageId)
          .eq('is_active', true);
    } catch (e) {
      print('Error: $e');
      return [];
    }
  }

  static Future<void> refresh() async => await loadPackages();
}