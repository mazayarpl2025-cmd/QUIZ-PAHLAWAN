// lib/quizpahlawan.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'hamidrusdi page.dart';
import 'kh_masjkur_page.dart';
import 'abdul_manan_wijaya_page.dart';
import 'abdul_gani_page.dart';
import 'services/quiz_progress_service.dart';
import 'services/supabase_service.dart';

// ==================== QUIZ MENU BUTTON COMPONENT ====================
class QuizMenuButton extends StatelessWidget {
  final String quizId;
  final String quizTitle;
  final VoidCallback? onRestart;

  const QuizMenuButton({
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
        content: Text(
            'Are you sure you want to restart "$quizTitle"? All progress for this quiz will be lost.'),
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
        content: const Text(
            'Are you sure you want to reset ALL quizzes? This action cannot be undone.'),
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

// ==================== HERO QUIZ ITEM CLASS ====================
class HeroQuizItem {
  final String id;
  final int level;
  final String title;
  final String name;
  final String imageAsset;
  final double imageWidth;
  final Widget Function(int level)? destinationPageBuilder;

  const HeroQuizItem({
    required this.id,
    required this.level,
    required this.title,
    required this.name,
    required this.imageAsset,
    this.imageWidth = 120,
    this.destinationPageBuilder,
  });

  HeroQuizItem copyWith({int? level}) {
    return HeroQuizItem(
      id: id,
      level: level ?? this.level,
      title: title,
      name: name,
      imageAsset: imageAsset,
      imageWidth: imageWidth,
      destinationPageBuilder: destinationPageBuilder,
    );
  }
}

// ==================== QUIZ CARD WIDGET ====================
class QuizCardWidget extends StatelessWidget {
  final HeroQuizItem item;
  final VoidCallback onTap;

  const QuizCardWidget({required this.item, required this.onTap});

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
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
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
                            'Pelajari',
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
                    image: const AssetImage('assets/monumen1.png'),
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
                      Icons.person,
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

// ==================== MAIN QUIZ PAHLAWAN PAGE ====================
class QuizPahlawanPage extends StatefulWidget {
  final String? selectedQuizId;
  final String? quizTitle;
  final String? quizDescription;

  const QuizPahlawanPage({
    super.key,
    this.selectedQuizId,
    this.quizTitle,
    this.quizDescription,
  });

  @override
  State<QuizPahlawanPage> createState() => _QuizPahlawanPageState();
}

class _QuizPahlawanPageState extends State<QuizPahlawanPage> {
  List<HeroQuizItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzesFromSupabase();
  }

  Future<void> _loadQuizzesFromSupabase() async {
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final response = await supabase
          .from('quizzes')
          .select('*')
          .eq('category', 'pahlawan')
          .eq('is_active', true)
          .order('created_at', ascending: true);

      final List<HeroQuizItem> loadedItems = [];

      for (var quiz in response) {
        String imageAsset = 'assets/hamidrusdi.png';
        final id = quiz['id'] as String;

        if (id.contains('hamid_rusdi') || id.contains('hamidrusdi')) {
          imageAsset = 'assets/hamidrusdi.png';
        } else if (id.contains('masjkur') || id.contains('kh_masjkur')) {
          imageAsset = 'assets/khmasjur.png';
        } else if (id.contains('manan') || id.contains('abdul_manan')) {
          imageAsset = 'assets/abdulmananwijaya.png';
        } else if (id.contains('gani') || id.contains('abdul_gani')) {
          imageAsset = 'assets/abdulgani.png';
        }

        loadedItems.add(HeroQuizItem(
          id: id,
          level: 1,
          title: 'QUIZ PAHLAWAN',
          name: quiz['hero_name'] ?? quiz['title'] ?? 'Pahlawan',
          imageAsset: imageAsset,
          destinationPageBuilder: _getPageBuilderForQuiz(id),
        ));
      }

      _items = loadedItems;
    } catch (e) {
      print('Error loading quizzes: $e');
      _items = _getFallbackItems();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<HeroQuizItem> _getFallbackItems() {
    return [
      const HeroQuizItem(
        id: 'pahlawan_hamid_rusdi',
        level: 1,
        title: 'QUIZ PAHLAWAN',
        name: 'Hamid Rusdi',
        imageAsset: 'assets/hamidrusdi.png',
      ),
      const HeroQuizItem(
        id: 'pahlawan_kh_masjkur',
        level: 1,
        title: 'QUIZ PAHLAWAN',
        name: 'K.H Masjkur',
        imageAsset: 'assets/khmasjur.png',
      ),
      const HeroQuizItem(
        id: 'pahlawan_abdul_manan_wijaya',
        level: 1,
        title: 'QUIZ PAHLAWAN',
        name: 'Abdul Manan Wijaya',
        imageAsset: 'assets/abdulmananwijaya.png',
      ),
      const HeroQuizItem(
        id: 'pahlawan_abdul_gani',
        level: 1,
        title: 'QUIZ PAHLAWAN',
        name: 'Abdul Gani',
        imageAsset: 'assets/abdulgani.png',
        imageWidth: 96,
      ),
    ];
  }

  Widget Function(int level)? _getPageBuilderForQuiz(String quizId) {
    if (quizId.contains('hamid_rusdi') || quizId == 'pahlawan_hamid_rusdi') {
      return (level) => HamidRusdiPage(currentLevel: level);
    } else if (quizId.contains('masjkur') || quizId == 'pahlawan_kh_masjkur') {
      return (level) => KhMasjkurPage(currentLevel: level);
    } else if (quizId.contains('manan') ||
        quizId == 'pahlawan_abdul_manan_wijaya') {
      return (level) => AbdulMananWijayaPage(currentLevel: level);
    } else if (quizId.contains('gani') || quizId == 'pahlawan_abdul_gani') {
      return (level) => AbdulGaniPage(currentLevel: level);
    }
    return null;
  }

  void _refreshPage() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg =
        theme.appBarTheme.foregroundColor ?? theme.textTheme.bodyLarge?.color;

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
          widget.quizTitle ?? 'Quiz Pahlawan Malang',
          style: theme.appBarTheme.titleTextStyle ??
              TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 18),
        ),
        actions: [
          QuizMenuButton(
            quizId: widget.selectedQuizId ?? 'pahlawan',
            quizTitle: widget.quizTitle ?? 'Pahlawan Malang',
            onRestart: _refreshPage,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              bottom: false,
              child: ValueListenableBuilder<List<QuizProgress>>(
                valueListenable: QuizProgressService.progress,
                builder: (context, progresses, _) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final progress = progresses.firstWhere(
                        (p) => p.id == item.id,
                        orElse: () => QuizProgress(
                          id: item.id,
                          title: item.name,
                          category: 'Pahlawan',
                          level: 1,
                        ),
                      );
                      final updatedItem = item.copyWith(level: progress.level);
                      return QuizCardWidget(
                        item: updatedItem,
                        onTap: () {
                          if (updatedItem.destinationPageBuilder != null) {
                            final destinationPage = updatedItem
                                .destinationPageBuilder!(progress.level);
                            Get.to(() => destinationPage)?.then((_) {
                              _refreshPage();
                            });
                          } else {
                            Get.snackbar(
                              'Info',
                              'Quiz "${updatedItem.name}" belum tersedia',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
