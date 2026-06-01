// lib/package_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/homepage_quiz_package.dart';
import 'package:get/get.dart';
import 'services/homepage_quiz_service.dart';
import 'services/quiz_progress_service.dart';
import 'quizpahlawan.dart';
import 'QuizMonumen.dart';

class PackageDetailPage extends StatefulWidget {
  final HomepageQuizPackage package;
  
  const PackageDetailPage({super.key, required this.package});

  @override
  State<PackageDetailPage> createState() => _PackageDetailPageState();
}

class _PackageDetailPageState extends State<PackageDetailPage> {
  List<Map<String, dynamic>> _quizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    setState(() => _isLoading = true);
    _quizzes = await HomepageQuizService.getQuizzesInPackage(widget.package.id);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.package.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _quizzes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.quiz_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada quiz di paket ini',
                        style: TextStyle(color: theme.textTheme.bodySmall?.color),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _quizzes.length,
                  itemBuilder: (context, index) {
                    final quiz = _quizzes[index];
                    final progress = QuizProgressService.getProgress(quiz['id']);
                    final currentLevel = progress?.level ?? 1;
                    final maxLevel = (quiz['levels'] as Map<String, dynamic>?)?.length ?? 3;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                        ),
                        title: Text(
                          quiz['title'] ?? 'Quiz',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Level $currentLevel / $maxLevel',
                          style: TextStyle(color: theme.textTheme.bodySmall?.color),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: currentLevel >= maxLevel
                                    ? Colors.green.withOpacity(0.1)
                                    : theme.colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                currentLevel >= maxLevel ? 'Completed' : 'Level $currentLevel',
                                style: TextStyle(
                                  color: currentLevel >= maxLevel ? Colors.green : theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                        onTap: () {
                          // Navigasi ke quiz page berdasarkan kategori
                          final category = quiz['category'] ?? 'pahlawan';
                          if (category == 'pahlawan') {
                            Get.to(() => QuizPahlawanPage(
                                  selectedQuizId: quiz['id'],
                                  quizTitle: quiz['title'], quizDescription: quiz['description'] ?? '',
                                ));
                          } else if (category == 'monumen') {
                            Get.to(() => QuizMonumenPage(
                                  selectedQuizId: quiz['id'],
                                  quizTitle: quiz['title'], quizDescription: quiz['description'] ?? '',
                                ));
                          } else {
                            Get.snackbar('Info', 'Quiz sedang dalam pengembangan');
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }
}