import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'score_service.dart';
import 'history_service.dart';
import 'services/quiz_progress_service.dart';
import 'quiz_data_service.dart';

class QuizAbdulMananWijayaPage extends StatefulWidget {
  final int currentLevel;
  static const String quizId = 'pahlawan_abdul_manan_wijaya';

  const QuizAbdulMananWijayaPage({super.key, this.currentLevel = 1});

  @override
  State<QuizAbdulMananWijayaPage> createState() =>
      _QuizAbdulMananWijayaPageState();
}

class _QuizAbdulMananWijayaPageState extends State<QuizAbdulMananWijayaPage> {
  late List<Question> questions;

  int currentIndex = 0;
  int? selectedOptionIndex;
  bool answered = false;
  int score = 0;
  int currentLevel = 1;

  bool _isProcessing = false;
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    currentLevel = widget.currentLevel;
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    questions = await QuizDataService.getQuestionsForLevel(
      QuizAbdulMananWijayaPage.quizId,
      currentLevel,
    );
  }

  void _showExitDialog(BuildContext context) {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah Anda yakin ingin keluar dari quiz?'),
        actions: [
          TextButton(
            onPressed: () {
              _isDialogShowing = false;
              Get.back();
            },
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () {
              _isDialogShowing = false;
              Get.back();
              Get.back();
            },
            child: const Text('Ya, keluar'),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  Color _buttonColor(int optionIndex) {
    if (!answered) return Theme.of(context).cardColor;
    if (optionIndex == selectedOptionIndex) {
      final correctIndex = questions[currentIndex].correctIndex;
      return optionIndex == correctIndex
          ? const Color(0xFF4CAF50)
          : const Color(0xFFFF6B6B);
    }
    return Theme.of(context).cardColor;
  }

  void _onOptionTap(int optionIndex) {
    if (answered || _isProcessing) return;
    setState(() {
      selectedOptionIndex = optionIndex;
      answered = true;
      if (optionIndex == questions[currentIndex].correctIndex) score += 1;
    });
  }

  void _goToNext() {
    if (_isProcessing) return;

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedOptionIndex = null;
        answered = false;
      });
    } else {
      _showResultDialog();
    }
  }

  Future<void> _showPerfectScoreAnimation(int bonusPoints) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    final dialogFuture = Get.dialog(
      PopScope(
        canPop: false,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '🏆 PERFECT! 🏆',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '$score / ${questions.length}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.stars,
                                  color: Colors.amber, size: 28),
                              const SizedBox(width: 8),
                              Text(
                                '+$bonusPoints BONUS!',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    await Future.delayed(const Duration(seconds: 2));
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    await dialogFuture;
    _isDialogShowing = false;
  }

  Future<void> _showLevelUpAnimation(int oldLevel, int newLevel) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    await Get.dialog(
      PopScope(
        canPop: false,
        child: Material(
          color: Colors.black.withOpacity(0.7),
          child: Center(
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 300,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber.shade600, Colors.orange.shade800],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎉✨🌟🎊', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 16),
                        const Text(
                          'LEVEL UP!',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Quiz Pahlawan',
                          style: TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Level $oldLevel',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_downward,
                                      color: Colors.grey, size: 16),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: const [
                                  BoxShadow(color: Colors.amber, blurRadius: 12)
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Level $newLevel',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_upward,
                                      color: Colors.green, size: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '+50 Bonus Points!',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );

    _isDialogShowing = false;
  }

  Future<void> _showResultDialog() async {
    if (_isDialogShowing || _isProcessing) return;

    final percentage =
        questions.isEmpty ? 0 : (100 * score / questions.length).round();
    final isPerfect = percentage == 100;
    final isPerfectFive = isPerfect && questions.length == 5;

    _isDialogShowing = true;

    Future<void> finishAndExit() async {
      if (_isProcessing) return;
      _isProcessing = true;

      int pointsEarned = score * ScoreService.pointsPerCorrectAnswer;
      int bonusPoints = 0;
      if (isPerfect) {
        bonusPoints = 100;
        pointsEarned += bonusPoints;
      }

      await ScoreService.addPointsAndSync(pointsEarned);

      await QuizProgressService.updateProgress(
        QuizAbdulMananWijayaPage.quizId,
        score,
        questions.length,
        bonusPoints: isPerfect ? 100 : 0,
      );

      await ScoreService.checkAndAwardCategoryBonus('Pahlawan');

      await HistoryService.addQuizEntry(
        quizTitle: 'QUIZ PAHLAWAN',
        levelLabel: 'LEVEL : $currentLevel',
        heroName: 'Abdul Manan Wijaya',
      );

      _isDialogShowing = false;

      if (bonusPoints > 0) {
        await _showPerfectScoreAnimation(bonusPoints);
      }

      if (isPerfect && currentLevel < 3) {
        await _showLevelUpAnimation(currentLevel, currentLevel + 1);
      }

      _isProcessing = false;
      Get.back();
      Get.back();
    }

    if (isPerfectFive) {
      await Get.dialog(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: finishAndExit,
          child: Material(
            color: Colors.black.withOpacity(0.65),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Skor sempurna!',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.green,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$score / ${questions.length}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Ketuk di mana saja untuk keluar',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        barrierDismissible: true,
      );
      return;
    }

    await Get.dialog(
      AlertDialog(
        title: Text(isPerfect ? '🎉 Quiz Selesai! 🎉' : 'Quiz Selesai'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Skor Anda: $score dari ${questions.length}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '$percentage% benar',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isPerfect
                        ? Colors.green
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _restartQuiz();
              _isDialogShowing = false;
            },
            child: const Text('Ulangi'),
          ),
          FilledButton(
            onPressed: () async {
              Get.back();
              await finishAndExit();
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _restartQuiz() {
    setState(() {
      currentIndex = 0;
      selectedOptionIndex = null;
      answered = false;
      score = 0;
    });
  }

  Widget _buildOption(String text, int optionIndex) {
    final bg = _buttonColor(optionIndex);
    final defaultBg = Theme.of(context).cardColor;
    final defaultTextColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final isDefault = bg.value == defaultBg.value;

    return SizedBox(
      width: double.infinity,
      child: Material(
        elevation: 4,
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap:
                answered || _isProcessing ? null : () => _onOptionTap(optionIndex),
            child: Container(
              height: 54,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDefault ? defaultTextColor : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final q = questions.isEmpty ? null : questions[currentIndex];

    if (q == null) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Material(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showExitDialog(context),
                      child: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Level $currentLevel • ',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            Text(
                              'Soal ${currentIndex + 1} dari ${questions.length}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (currentIndex + 1) / questions.length,
                            minHeight: 5,
                            backgroundColor: Theme.of(context).cardColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 22),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context)
                              .shadowColor
                              .withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      q.text,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: q.options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _buildOption(q.options[i], i),
                ),
              ),
            ),
            if (answered && q.explanation != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  q.explanation!,
                  style: GoogleFonts.poppins(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
              )
            else
              const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: (answered && !_isProcessing) ? _goToNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: (answered && !_isProcessing)
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    currentIndex < questions.length - 1 ? 'Lanjut' : 'Selesai',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}