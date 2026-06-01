class QuizLevel {
  final int levelNumber;
  final String title;
  final String description;
  final bool isLocked;
  final int requiredScore;
  final String materi;
  final List<QuizQuestion> questions;

  QuizLevel({
    required this.levelNumber,
    required this.title,
    this.description = '',
    this.isLocked = true,
    this.requiredScore = 100,
    this.materi = '',
    this.questions = const [],
  });

  Map<String, dynamic> toJson() => {
    'level_number':  levelNumber,
    'title':         title,
    'description':   description,
    'isLocked':      isLocked,
    'requiredScore': requiredScore,
    'materi':        materi,
    'questions':     questions.map((q) => q.toJson()).toList(),
  };
}

class QuizQuestion {
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  QuizQuestion({
    required this.questionText,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  Map<String, dynamic> toJson() => {
    'question_text': questionText,
    'options':       options,
    'correct_index': correctIndex,
    'explanation':   explanation,
  };
}
