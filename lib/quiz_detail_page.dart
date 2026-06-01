// lib/quiz_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/achievement_service.dart';
import 'package:get/get.dart';
import 'services/quiz_progress_service.dart';
import 'score_service.dart';

class QuizDetailPage extends StatefulWidget {
  final Map<String, dynamic> quiz;
  final String packageId;

  const QuizDetailPage({
    super.key,
    required this.quiz,
    required this.packageId,
  });

  @override
  State<QuizDetailPage> createState() => _QuizDetailPageState();
}

class _QuizDetailPageState extends State<QuizDetailPage> {
  int _currentLevel = 1;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  int _selectedOption = -1;
  bool _showMateri = true;

  late Map<String, dynamic> _levelData;
  late List<dynamic> _questions;
  late String _materi;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  void _loadProgress() {
    final progress = QuizProgressService.getProgress(widget.quiz['id']);
    if (progress != null) {
      _currentLevel = progress.level > QuizProgressService.maxLevelPerQuiz
          ? 1
          : progress.level;
    }
    _loadLevelData();
  }

  void _loadLevelData() {
    final levels = widget.quiz['levels'] as Map<String, dynamic>;
    _levelData = levels[_currentLevel.toString()];
    _materi = _levelData['materi'] ?? '';
    _questions = _levelData['questions'] ?? [];
    _currentQuestionIndex = 0;
    _score = 0;
    _isAnswered = false;
    _selectedOption = -1;
    _showMateri = true;
    setState(() {});
  }

  void _startQuiz() => setState(() => _showMateri = false);

  void _answerQuestion(int optionIndex) {
    if (_isAnswered) return;

    setState(() {
      _isAnswered = true;
      _selectedOption = optionIndex;
      final isCorrect =
          optionIndex == _questions[_currentQuestionIndex]['correctIndex'];
      if (isCorrect) _score++;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_currentQuestionIndex + 1 < _questions.length) {
        setState(() {
          _currentQuestionIndex++;
          _isAnswered = false;
          _selectedOption = -1;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  void _finishQuiz() async {
    final totalQuestions = _questions.length;
    final isPerfect = _score == totalQuestions;

    if (isPerfect) {
      await ScoreService.addScore(100);

      final existingProgress =
          QuizProgressService.getProgress(widget.quiz['id']);
      final completedLevels =
          Set<int>.from(existingProgress?.completedLevels ?? {});
      completedLevels.add(_currentLevel);

      final isLastLevel = _currentLevel >= QuizProgressService.maxLevelPerQuiz;
      final nextLevel = isLastLevel ? _currentLevel : _currentLevel + 1;
      final achievementUnlocked = isLastLevel;

      final newProgress = QuizProgress(
        id: widget.quiz['id'],
        title: widget.quiz['title'],
        category: widget.quiz['category'] ?? 'pahlawan',
        level: nextLevel,
        achievementUnlocked: achievementUnlocked ||
            (existingProgress?.achievementUnlocked ?? false),
        completedLevels: completedLevels,
        timesCompleted: (existingProgress?.timesCompleted ?? 0) + 1,
        totalScore: (existingProgress?.totalScore ?? 0) + (_score * 100),
      );

      final currentList =
          List<QuizProgress>.from(QuizProgressService.progress.value);
      final index = currentList.indexWhere((p) => p.id == widget.quiz['id']);
      if (index != -1) {
        currentList[index] = newProgress;
      } else {
        currentList.add(newProgress);
      }
      QuizProgressService.progress.value = [...currentList];
      await QuizProgressService.saveProgressToFirestore();

      await AchievementService.onLevelComplete(
        quizId: widget.quiz['id'] ?? widget.quiz['package_id'] ?? '',
        quizTitle: widget.quiz['title'] ?? 'Quiz',
        levelCompleted: _currentLevel,
        score: _score,
        totalLevelsInPackage: 3, // atau ambil dari data
        completedLevelsInPackage: newProgress.completedLevels,
      );

      if (achievementUnlocked) {
        _showAchievementDialog();
      } else {
        _showLevelUpDialog(nextLevel);
      }
    } else {
      _showTryAgainDialog();
    }
  }

  void _showLevelUpDialog(int nextLevel) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.emoji_events, size: 50, color: Colors.amber),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Selamat! 🎉',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Anda mendapatkan nilai sempurna!',
                style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text('Level $_currentLevel selesai!',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Level $nextLevel sekarang terbuka',
                style: TextStyle(color: Colors.green[700])),
            const SizedBox(height: 4),
            const Text('+100 Poin',
                style: TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentLevel = nextLevel;
                _loadLevelData();
              });
            },
            child: const Text('Lanjutkan ke Level Berikutnya'),
          ),
        ],
      ),
    );
  }

  void _showAchievementDialog() async {
    await ScoreService.addScore(500);
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title:
            const Icon(Icons.workspace_premium, size: 50, color: Colors.amber),
        content: SingleChildScrollView(
          // ← Tambahkan SingleChildScrollView
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🏆 Achievement Unlocked! 🏆',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Anda menyelesaikan semua level quiz\n"${widget.quiz['title']}"!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: const [
                    Text('+100 Poin (Level 3)',
                        style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                    SizedBox(height: 4),
                    Text('+500 Poin Bonus Achievement!',
                        style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Get.back();
            },
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _showTryAgainDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.sentiment_dissatisfied,
            size: 50, color: Colors.orange),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Belum sempurna!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Skor Anda: $_score/${_questions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Kamu harus mendapat nilai sempurna\nuntuk membuka level berikutnya!',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentQuestionIndex = 0;
                _score = 0;
                _isAnswered = false;
                _selectedOption = -1;
                _showMateri = true;
              });
            },
            child: const Text('Coba Lagi'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Get.back();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.quiz['title'] ?? 'Quiz'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: _showMateri ? _buildMateriPage(theme) : _buildQuizPage(theme),
    );
  }

  // ── Halaman Materi — vertikal center ────────────────────────────────────────
  Widget _buildMateriPage(ThemeData theme) {
    final imageUrl = widget.quiz['image_url'] ?? '';
    final levelName = _currentLevel == 1
        ? 'Dasar'
        : (_currentLevel == 2 ? 'Menengah' : 'Mahir');

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          // Pastikan konten bisa scroll kalau layar kecil,
          // tapi tetap center kalau layar besar
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center, // ← vertikal center
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Gambar pahlawan
                    ClipOval(
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  _avatarPlaceholder(),
                            )
                          : _avatarPlaceholder(),
                    ),
                    const SizedBox(height: 12),

                    // Level badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Level $_currentLevel • $levelName',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Judul
                    Text(
                      widget.quiz['title'] ?? 'Quiz',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // Materi
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.menu_book_rounded,
                                  size: 16, color: theme.primaryColor),
                              const SizedBox(width: 6),
                              Text(
                                'Materi Pembelajaran',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: theme.textTheme.bodyLarge?.color,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _materi,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tombol Mulai
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _startQuiz,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[800],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Mulai Quiz',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _avatarPlaceholder() {
    return Container(
      width: 100,
      height: 100,
      color: Colors.grey[300],
      child: const Icon(Icons.person, size: 50, color: Colors.grey),
    );
  }

  // ── Halaman Quiz ─────────────────────────────────────────────────────────────
  Widget _buildQuizPage(ThemeData theme) {
    if (_currentQuestionIndex >= _questions.length) {
      return const Center(child: CircularProgressIndicator());
    }

    final question = _questions[_currentQuestionIndex];
    final options = List<String>.from(question['options']);
    final correctIndex = question['correctIndex'];

    return Column(
      children: [
        // Progress bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Level $_currentLevel',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('Soal ${_currentQuestionIndex + 1}/${_questions.length}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('Skor: $_score',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / _questions.length,
                backgroundColor: Colors.grey[300],
                color: Colors.red[800],
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
            ],
          ),
        ),

        // Soal & Pilihan — vertikal center kalau sedikit konten
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Kartu soal
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.08),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Text(
                              question['text'],
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w500),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Pilihan jawaban
                          ...List.generate(options.length, (index) {
                            final isSelected =
                                _isAnswered && _selectedOption == index;
                            final isCorrect =
                                _isAnswered && index == correctIndex;

                            Color bgColor = theme.brightness == Brightness.dark
                                ? Colors.grey[800]!
                                : Colors.grey[100]!;
                            if (isSelected && isCorrect)
                              bgColor = Colors.green[100]!;
                            if (isSelected && !isCorrect)
                              bgColor = Colors.red[100]!;
                            if (!isSelected &&
                                _isAnswered &&
                                index == correctIndex)
                              bgColor = Colors.green[100]!;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Material(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: _isAnswered
                                      ? null
                                      : () => _answerQuestion(index),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: Colors.red[800],
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              String.fromCharCode(65 + index),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            options[index],
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                        ),
                                        if (_isAnswered &&
                                            index == correctIndex)
                                          const Icon(Icons.check_circle,
                                              color: Colors.green, size: 18),
                                        if (_isAnswered &&
                                            isSelected &&
                                            !isCorrect)
                                          const Icon(Icons.cancel,
                                              color: Colors.red, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
