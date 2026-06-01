// lib/services/quiz_management_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quiz_models.dart';

class QuizManagementService {
  static final SupabaseClient _supabase = Supabase.instance.client;
  
  static const List<String> _adminEmails = [
    'mazayaannabidah@gmail.com',
    'mazayarpl2025@gmail.com',
  ];

  static Future<bool> isAdmin() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;
    return _adminEmails.contains(user.email);
  }

  // Buat quiz baru
  static Future<String?> createQuiz({
    required String title,
    required String heroName,
    required String description,
    String category = 'pahlawan',
    String imageUrl = '',
  }) async {
    if (!(await isAdmin())) throw Exception('Hanya admin yang bisa membuat quiz');

    final now = DateTime.now().toIso8601String();
    final quizData = {
      'title': title,
      'heroName': heroName,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'is_active': true,
      'created_at': now,
      'updated_at': now,
      'levels': {
        '1': {
          'title': 'Level 1',
          'requiredScore': 100,
          'isLocked': false,
          'materi': '',
          'questions': []
        },
        '2': {
          'title': 'Level 2',
          'requiredScore': 100,
          'isLocked': true,
          'materi': '',
          'questions': []
        },
        '3': {
          'title': 'Level 3',
          'requiredScore': 100,
          'isLocked': true,
          'materi': '',
          'questions': []
        },
      }
    };

    final response = await _supabase.from('quizzes').insert(quizData).select();
    return response.first['id'];
  }

  // Update level quiz
  static Future<void> updateLevels(String quizId, Map<String, dynamic> levels) async {
    if (!(await isAdmin())) throw Exception('Hanya admin');
    
    await _supabase
        .from('quizzes')
        .update({
          'levels': levels,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', quizId);
  }

  // Hapus quiz
  static Future<void> deleteQuiz(String quizId) async {
    if (!(await isAdmin())) throw Exception('Hanya admin');
    await _supabase.from('quizzes').delete().eq('id', quizId);
  }

  // Ambil semua quiz (untuk admin)
  static Stream<List<Map<String, dynamic>>> getAllQuizzes() {
    return _supabase
        .from('quizzes')
        .select('*')
        .order('created_at', ascending: false)
        .asStream();
  }
}