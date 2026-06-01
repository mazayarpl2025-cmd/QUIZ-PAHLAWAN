import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class QuizAdminService {
  static final supabase = Supabase.instance.client;

  // Quiz CRUD
  static Future<List<Map<String, dynamic>>> getAllQuizzes() async {
    try {
      final response =
          await supabase.from('quizzes').select('*').order('created_at');
      return response;
    } catch (e) {
      debugPrint('Error getting quizzes: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getQuiz(String quizId) async {
    try {
      final response =
          await supabase.from('quizzes').select('*').eq('id', quizId).single();
      return response;
    } catch (e) {
      debugPrint('Error getting quiz: $e');
      return null;
    }
  }

  static Future<void> createQuiz(Map<String, dynamic> quizData) async {
    try {
      await supabase.from('quizzes').insert(quizData);
    } catch (e) {
      debugPrint('Error creating quiz: $e');
      rethrow;
    }
  }

  static Future<void> updateQuiz(
      String quizId, Map<String, dynamic> quizData) async {
    try {
      await supabase.from('quizzes').update(quizData).eq('id', quizId);
    } catch (e) {
      debugPrint('Error updating quiz: $e');
      rethrow;
    }
  }

  static Future<void> deleteQuiz(String quizId) async {
    try {
      await supabase.from('quizzes').delete().eq('id', quizId);
    } catch (e) {
      debugPrint('Error deleting quiz: $e');
      rethrow;
    }
  }

  // Level CRUD
  static Future<void> createLevel(Map<String, dynamic> levelData) async {
    try {
      await supabase.from('quiz_levels').insert(levelData);
    } catch (e) {
      debugPrint('Error creating level: $e');
      rethrow;
    }
  }

  static Future<void> updateLevel(
      int levelId, Map<String, dynamic> levelData) async {
    try {
      await supabase.from('quiz_levels').update(levelData).eq('id', levelId);
    } catch (e) {
      debugPrint('Error updating level: $e');
      rethrow;
    }
  }

  static Future<void> deleteLevel(int levelId) async {
    try {
      await supabase.from('quiz_levels').delete().eq('id', levelId);
    } catch (e) {
      debugPrint('Error deleting level: $e');
      rethrow;
    }
  }

  // Question CRUD
  static Future<List<Map<String, dynamic>>> getQuestions(
      String quizId, int levelNumber) async {
    try {
      final response = await supabase
          .from('quiz_questions')
          .select()
          .eq('quiz_id', quizId)
          .eq('level_number', levelNumber)
          .order('id');
      return response;
    } catch (e) {
      debugPrint('Error getting questions: $e');
      return [];
    }
  }

  static Future<void> createQuestion(Map<String, dynamic> questionData) async {
    try {
      await supabase.from('quiz_questions').insert(questionData);
    } catch (e) {
      debugPrint('Error creating question: $e');
      rethrow;
    }
  }

  static Future<void> updateQuestion(
      int questionId, Map<String, dynamic> questionData) async {
    try {
      await supabase
          .from('quiz_questions')
          .update(questionData)
          .eq('id', questionId);
    } catch (e) {
      debugPrint('Error updating question: $e');
      rethrow;
    }
  }

  static Future<void> deleteQuestion(int questionId) async {
    try {
      await supabase.from('quiz_questions').delete().eq('id', questionId);
    } catch (e) {
      debugPrint('Error deleting question: $e');
      rethrow;
    }
  }
}
