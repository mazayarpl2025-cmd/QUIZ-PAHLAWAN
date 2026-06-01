// lib/history_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryEntry {
  final String quizTitle;
  final String levelLabel;
  final String heroName;
  final String imagePath;
  final DateTime completedAt;

  const HistoryEntry({
    required this.quizTitle,
    required this.levelLabel,
    required this.heroName,
    required this.imagePath,
    required this.completedAt,
  });

  String get timeString {
    final h = completedAt.hour.toString().padLeft(2, '0');
    final m = completedAt.minute.toString().padLeft(2, '0');
    final d = completedAt.day.toString().padLeft(2, '0');
    final mon = completedAt.month.toString().padLeft(2, '0');
    final y = completedAt.year;
    return '$d/$mon/$y $h.$m';
  }

  Map<String, dynamic> toJson() => {
    'quizTitle': quizTitle,
    'levelLabel': levelLabel,
    'heroName': heroName,
    'imagePath': imagePath,
    'completedAt': completedAt.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    quizTitle: json['quizTitle'],
    levelLabel: json['levelLabel'],
    heroName: json['heroName'],
    imagePath: json['imagePath'],
    completedAt: DateTime.parse(json['completedAt']),
  );
}

class HistoryService {
  static final ValueNotifier<List<HistoryEntry>> entries = 
      ValueNotifier<List<HistoryEntry>>([]);
  static const String _historyKeyPrefix = 'quiz_history_';

  static String _getStorageKey() {
    final user = Supabase.instance.client.auth.currentUser;
    final userId = user?.id ?? 'anonymous';
    return '$_historyKeyPrefix$userId';
  }

  static Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getStorageKey();
    final historyJson = prefs.getStringList(key);
    
    if (historyJson != null && historyJson.isNotEmpty) {
      entries.value = historyJson
          .map((json) => HistoryEntry.fromJson(jsonDecode(json)))
          .toList();
    } else {
      entries.value = [];
    }
  }

  static String getImageForQuiz(String quizTitle) {
    switch (quizTitle) {
      case 'QUIZ PAHLAWAN':
        return 'assets/hamidrusdi.png';
      case 'QUIZ MONUMEN HAMID RUSDI':
        return 'assets/monumen1.png';
      case 'QUIZ MUSEUM':
        return 'assets/museum.png';
      case 'QUIZ MAKAM PAHLAWAN':
        return 'assets/makampahlawan.png';
      default:
        return 'assets/hamidrusdi.png';
    }
  }

  static Future<void> addQuizEntry({
    required String quizTitle,
    required String levelLabel,
    required String heroName,
    DateTime? completedAt,
  }) async {
    final entry = HistoryEntry(
      quizTitle: quizTitle,
      levelLabel: levelLabel,
      heroName: heroName,
      imagePath: getImageForQuiz(quizTitle),
      completedAt: completedAt ?? DateTime.now(),
    );
    
    // Add to beginning (newest first)
    final newList = [entry, ...entries.value];
    entries.value = newList;
    
    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final key = _getStorageKey();
    final jsonList = newList.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(key, jsonList);
  }

  static Future<void> clear() async {
    entries.value = [];
    final prefs = await SharedPreferences.getInstance();
    final key = _getStorageKey();
    await prefs.remove(key);
  }
}