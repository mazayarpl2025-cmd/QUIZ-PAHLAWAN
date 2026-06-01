import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'HAMIDRUSDIMONUMEN.dart';
import 'tugu_malang_page.dart';
import 'pesawat_mig21_page.dart';
import 'monumen_juang45_page.dart';
import 'services/quiz_progress_service.dart';

// ==================== MONUMENT QUIZ ITEM CLASS ====================
class _MonumentQuizItem {
  final String id;
  final int level;
  final String title;
  final String name;
  final String imageAsset;
  final Widget Function(int level)? monumentPageBuilder;
  final double imageWidth;

  const _MonumentQuizItem({
    required this.id,
    required this.level,
    required this.title,
    required this.name,
    required this.imageAsset,
    this.monumentPageBuilder,
    this.imageWidth = 120,
  });

  _MonumentQuizItem copyWith({int? level}) {
    return _MonumentQuizItem(
      id: id,
      level: level ?? this.level,
      title: title,
      name: name,
      imageAsset: imageAsset,
      monumentPageBuilder: monumentPageBuilder,
      imageWidth: imageWidth,
    );
  }
}

// ==================== MONUMENT CARD WIDGET ====================
class _MonumentCard extends StatelessWidget {
  final _MonumentQuizItem item;
  final VoidCallback onTap;

  const _MonumentCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double imageWidth = item.imageWidth;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: theme.textTheme.bodyMedium,
                          children: [
                            TextSpan(
                              text: 'LEVEL ',
                              style: TextStyle(
                                color: theme.textTheme.bodySmall?.color,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: '${item.level}',
                              style: TextStyle(
                                color: theme.textTheme.bodyLarge?.color,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.name,
                        style: TextStyle(
                          color: theme.textTheme.bodyMedium?.color,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Masuk',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(width: imageWidth),
              ],
            ),
          ),
          Positioned(
            right: 8,
            top: 10,
            bottom: 10,
            width: imageWidth + 28,
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: imageWidth + 28,
                height: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(40),
                    bottomLeft: Radius.circular(40),
                  ),
                  image: DecorationImage(
                    image: const AssetImage('assets/monumen_background.png'),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.12),
                      BlendMode.dstATop,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 6,
            top: 6,
            bottom: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.imageAsset,
                width: imageWidth,
                height: imageWidth,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: imageWidth,
                    height: imageWidth,
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.location_on,
                      size: 48,
                      color: Colors.black26,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== QUIZ MENU BUTTON ====================
class MonumentQuizMenuButton extends StatelessWidget {
  final String quizId;
  final String quizTitle;
  final VoidCallback? onRestart;

  const MonumentQuizMenuButton({
    super.key,
    required this.quizId,
    required this.quizTitle,
    this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        if (value == 'restart') {
          _showRestartDialog(context);
        } else if (value == 'reset_all') {
          _showResetAllDialog(context);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'restart',
          child: Row(
            children: [
              Icon(Icons.refresh, size: 20),
              SizedBox(width: 12),
              Text('Restart This Quiz'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'reset_all',
          child: Row(
            children: [
              Icon(Icons.delete_sweep, size: 20, color: Colors.red),
              SizedBox(width: 12),
              Text('Reset All Quizzes', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _showRestartDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Restart Quiz'),
        content: Text('Are you sure you want to restart "$quizTitle"? All progress for this quiz will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _restartQuiz();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Restart'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showResetAllDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset All Quizzes'),
        content: const Text('Are you sure you want to reset ALL quizzes? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _resetAllQuizzes();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset All'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _restartQuiz() {
    final progress = QuizProgressService.getProgress(quizId);
    if (progress != null) {
      final newList = QuizProgressService.progress.value.map((p) {
        if (p.id == quizId) {
          return QuizProgress(
            id: p.id,
            title: p.title,
            category: p.category,
            level: 1,
            achievementUnlocked: false,
            completedLevels: {},
          );
        }
        return p;
      }).toList();
      QuizProgressService.progress.value = newList;
      
      Get.snackbar(
        'Success',
        '"$quizTitle" progress has been reset',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      
      onRestart?.call();
    }
  }

  void _resetAllQuizzes() {
    QuizProgressService.reset();
    Get.snackbar(
      'Success',
      'All quiz progress has been reset',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    onRestart?.call();
  }
}

// ==================== MAIN QUIZ MONUMEN PAGE ====================
class QuizMonumenPage extends StatefulWidget {
  final String? selectedQuizId;
  final String? quizTitle;
  final String? quizDescription;
  
  const QuizMonumenPage({
    super.key, 
    this.selectedQuizId, 
    this.quizTitle,
    this.quizDescription,
  });

  @override
  State<QuizMonumenPage> createState() => _QuizMonumenPageState();
}

class _QuizMonumenPageState extends State<QuizMonumenPage> {
  void _refreshPage() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = theme.appBarTheme.foregroundColor ?? theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Material(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Get.back(),
              child: const Center(
                child: Icon(Icons.chevron_left_rounded, size: 24),
              ),
            ),
          ),
        ),
        title: Text(
          widget.quizTitle ?? 'Quiz Monumen Kota Malang',
          style: theme.appBarTheme.titleTextStyle ??
              TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        actions: [
          MonumentQuizMenuButton(
            quizId: widget.selectedQuizId ?? 'monumen',
            quizTitle: widget.quizTitle ?? 'Monumen Kota Malang',
            onRestart: _refreshPage,
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<List<QuizProgress>>(
          valueListenable: QuizProgressService.progress,
          builder: (context, progresses, _) {
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final progress = progresses.firstWhere(
                  (p) => p.id == item.id,
                  orElse: () => QuizProgress(
                    id: item.id,
                    title: item.name,
                    category: 'Monumen',
                    level: 1,
                  ),
                );
                final updatedItem = item.copyWith(level: progress.level);
                return _MonumentCard(
                  item: updatedItem,
                  onTap: () {
                    if (updatedItem.monumentPageBuilder != null) {
                      final destination = updatedItem.monumentPageBuilder!(progress.level);
                      Get.to(() => destination)?.then((_) {
                        _refreshPage();
                      });
                      return;
                    }

                    Get.snackbar(
                      'Info',
                      'Fitur "${updatedItem.name}" belum tersedia',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  static final List<_MonumentQuizItem> items = [
    const _MonumentQuizItem(
      id: 'monumen_patung_hamid_rusdi',
      level: 1,
      title: 'QUIZ MONUMEN',
      name: 'Patung Hamid Rusdi',
      imageAsset: 'assets/monumenhamidrusdi.png',
      monumentPageBuilder: _buildHamidRusdiMonumentPage,
    ),
    const _MonumentQuizItem(
      id: 'monumen_tugu_malang',
      level: 1,
      title: 'QUIZ MONUMEN',
      name: 'Tugu Malang',
      imageAsset: 'assets/tugu.png',
      monumentPageBuilder: _buildTuguMalangPage,
    ),
    const _MonumentQuizItem(
      id: 'monumen_pesawat_mig21',
      level: 1,
      title: 'QUIZ MONUMEN',
      name: 'Pesawat Mig-21',
      imageAsset: 'assets/monumen3.png',
      monumentPageBuilder: _buildPesawatMig21Page,
    ),
    const _MonumentQuizItem(
      id: 'monumen_juang45',
      level: 1,
      title: 'QUIZ MONUMEN',
      name: 'Monumen Juang 45',
      imageAsset: 'assets/MONUMEN45.png',
      monumentPageBuilder: _buildMonumenJuang45Page,
    ),
  ];

  static Widget _buildHamidRusdiMonumentPage(int level) {
    return HamidRusdiMonumenPage(currentLevel: level);
  }

  static Widget _buildTuguMalangPage(int level) {
    return TuguMalangPage(currentLevel: level);
  }

  static Widget _buildPesawatMig21Page(int level) {
    return PesawatMig21Page(currentLevel: level);
  }

  static Widget _buildMonumenJuang45Page(int level) {
    return MonumenJuang45Page(currentLevel: level);
  }
}