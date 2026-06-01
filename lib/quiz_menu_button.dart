// quiz_menu_button.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/quiz_progress_service.dart';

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
              Text('Restart Quiz Progress'),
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
    );
  }

  void _restartQuiz() {
    // Reset progress for this specific quiz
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