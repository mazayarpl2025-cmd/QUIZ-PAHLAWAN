// search_history_service.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _historyKey = 'search_history';
  static final ValueNotifier<List<String>> searchHistory = ValueNotifier<List<String>>([]);
  static const int maxHistoryItems = 10;

  // Load history from SharedPreferences
  static Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey) ?? [];
    searchHistory.value = history;
  }

  // Add a search query to history
  static Future<void> addToHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    final prefs = await SharedPreferences.getInstance();
    List<String> history = List.from(searchHistory.value);
    
    // Remove if already exists
    history.remove(query);
    // Add to front
    history.insert(0, query);
    // Keep only max items
    if (history.length > maxHistoryItems) {
      history = history.sublist(0, maxHistoryItems);
    }
    
    searchHistory.value = history;
    await prefs.setStringList(_historyKey, history);
  }

  // Clear all history
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    searchHistory.value = [];
    await prefs.remove(_historyKey);
  }

  // Remove a specific item
  static Future<void> removeFromHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = List.from(searchHistory.value);
    history.remove(query);
    searchHistory.value = history;
    await prefs.setStringList(_historyKey, history);
  }
}