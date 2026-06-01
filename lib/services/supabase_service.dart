import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url:     'https://mttyclfloccfcesxtzxt.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im10dHljbGZsb2NjZmNlc3h0enh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk4ODIwMjksImV4cCI6MjA5NTQ1ODAyOX0.chRKDBH6zhMSQJoS_6t944mXP8GPv7v0NPPXBm_6XQE',
    );
  }
}
