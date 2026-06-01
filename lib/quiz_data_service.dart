// lib/quiz_data_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };
  }
  
  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      text: map['text'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctIndex: map['correctIndex'] ?? 0,
      explanation: map['explanation'],
    );
  }
}

class QuizDataService {
  static final supabase = Supabase.instance.client;
  
  // Cache untuk mengurangi request
  static final Map<String, Map<String, dynamic>> _quizCache = {};
  
  // Get questions untuk level tertentu
  static Future<List<Question>> getQuestionsForLevel(String quizId, int level) async {
    try {
      // Cek cache dulu
      Map<String, dynamic>? quizData;
      
      if (_quizCache.containsKey(quizId)) {
        quizData = _quizCache[quizId];
      } else {
        final response = await supabase
            .from('quizzes')
            .select('levels, title, category')
            .eq('id', quizId)
            .maybeSingle();
        
        if (response == null) {
          print('⚠️ Quiz not found: $quizId');
          return [];
        }
        
        quizData = response;
        _quizCache[quizId] = quizData;
      }
      
      final levels = quizData?['levels'] as Map<String, dynamic>?;
      if (levels == null) return [];
      
      final levelKey = level.toString();
      final levelData = levels[levelKey] as Map<String, dynamic>?;
      if (levelData == null) return [];
      
      final questionsData = levelData['questions'] as List? ?? [];
      
      return questionsData.map((q) => Question.fromMap(q)).toList();
      
    } catch (e) {
      print('❌ Error loading questions for $quizId level $level: $e');
      return [];
    }
  }
  
  // Get materi untuk level tertentu
  static Future<String> getMateriForLevel(String quizId, int level) async {
    try {
      Map<String, dynamic>? quizData;
      
      if (_quizCache.containsKey(quizId)) {
        quizData = _quizCache[quizId];
      } else {
        final response = await supabase
            .from('quizzes')
            .select('levels')
            .eq('id', quizId)
            .maybeSingle();
        
        if (response == null) return '';
        quizData = response;
        _quizCache[quizId] = quizData;
      }
      
      final levels = quizData?['levels'] as Map<String, dynamic>?;
      if (levels == null) return '';
      
      final levelKey = level.toString();
      final levelData = levels[levelKey] as Map<String, dynamic>?;
      
      return levelData?['materi'] ?? '';
      
    } catch (e) {
      print('Error loading materi: $e');
      return '';
    }
  }
  
  // Get title quiz
  static Future<String> getQuizTitle(String quizId) async {
    try {
      if (_quizCache.containsKey(quizId)) {
        return _quizCache[quizId]?['title'] ?? 'Quiz';
      }
      
      final response = await supabase
          .from('quizzes')
          .select('title')
          .eq('id', quizId)
          .maybeSingle();
      
      return response?['title'] ?? 'Quiz';
    } catch (e) {
      return 'Quiz';
    }
  }
  
  // Clear cache (panggil saat refresh)
  static void clearCache() {
    _quizCache.clear();
  }
  
  // Check if level is locked
  static Future<bool> isLevelLocked(String quizId, int level) async {
    try {
      final response = await supabase
          .from('quizzes')
          .select('levels')
          .eq('id', quizId)
          .maybeSingle();
      
      if (response == null) return level > 1;
      
      final levels = response['levels'] as Map<String, dynamic>?;
      if (levels == null) return level > 1;
      
      final levelKey = level.toString();
      final levelData = levels[levelKey] as Map<String, dynamic>?;
      
      return levelData?['isLocked'] ?? (level > 1);
      
    } catch (e) {
      return level > 1;
    }
  }
}