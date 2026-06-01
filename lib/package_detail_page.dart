// lib/package_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/homepage_quiz_package.dart';
import 'package:get/get.dart';
import 'services/homepage_quiz_service.dart';
import 'services/quiz_progress_service.dart';
import 'quiz_detail_page.dart'; // FIX: go directly to quiz, not the list page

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

  void _onQuizTap(Map<String, dynamic> quiz) {
    // FIX: navigate directly to QuizDetailPage (materi + quiz),
    // not QuizPahlawanPage/QuizMonumenPage (which are list pages)
    Get.to(() => QuizDetailPage(
          quiz: quiz,
          packageId: widget.package.id,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.package.title,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF192740)),
            )
          : _quizzes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.quiz_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada quiz di paket ini',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadQuizzes,
                  color: const Color(0xFF192740),
                  child: ValueListenableBuilder<List<QuizProgress>>(
                    // FIX: rebuild when progress changes so status updates live
                    valueListenable: QuizProgressService.progress,
                    builder: (context, progresses, _) {
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: _quizzes.length,
                        itemBuilder: (context, index) {
                          final quiz = _quizzes[index];

                          // FIX: read max_level from a dedicated field,
                          // not from levels map length (which may only have 1 key)
                          final maxLevel =
                              (quiz['max_level'] as int?) ??
                              (quiz['total_levels'] as int?) ??
                              3;

                          final progress = progresses.firstWhere(
                            (p) => p.id == quiz['id'],
                            orElse: () => QuizProgress(
                              id: quiz['id'],
                              title: quiz['title'] ?? '',
                              category: quiz['category'] ?? 'pahlawan',
                              level: 1,
                            ),
                          );

                          final currentLevel = progress.level;

                          // FIX: "Selesai" only when all levels are in completedLevels,
                          // not just when currentLevel >= maxLevel (level 1 start == maxLevel 1 was the bug)
                          final isCompleted =
                              progress.completedLevels.length >= maxLevel;

                          final imageUrl =
                              (quiz['image_url'] as String? ?? '').trim();

                          return _QuizCard(
                            number: index + 1,
                            title: quiz['title'] ?? 'Quiz',
                            imageUrl: imageUrl,
                            currentLevel: currentLevel,
                            maxLevel: maxLevel,
                            isCompleted: isCompleted,
                            onTap: () => _onQuizTap(quiz),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}

// ── Card widget ───────────────────────────────────────────────────────────────

class _QuizCard extends StatelessWidget {
  final int number;
  final String title;
  final String imageUrl;
  final int currentLevel;
  final int maxLevel;
  final bool isCompleted;
  final VoidCallback onTap;

  const _QuizCard({
    required this.number,
    required this.title,
    required this.imageUrl,
    required this.currentLevel,
    required this.maxLevel,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // ── Number badge ────────────────────────────────────────
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFF192740),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // ── Title + level info ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _Pill(
                          label: isCompleted
                              ? 'Selesai'
                              : 'Level $currentLevel',
                          color: isCompleted
                              ? const Color(0xFF22C55E)
                              : const Color(0xFF192740),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Level $currentLevel / $maxLevel',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // ── Hero image ──────────────────────────────────────────
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return const _ImagePlaceholder(loading: true);
                          },
                          errorBuilder: (_, __, ___) =>
                              const _ImagePlaceholder(loading: false),
                        )
                      : const _ImagePlaceholder(loading: false),
                ),
              ),

              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable small widgets ────────────────────────────────────────────────────

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final bool loading;

  const _ImagePlaceholder({required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEEF2FF),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF192740),
              ),
            )
          : const Icon(
              Icons.person_outline_rounded,
              size: 32,
              color: Color(0xFF9AA5BE),
            ),
    );
  }
}
