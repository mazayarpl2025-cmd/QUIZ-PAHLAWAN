import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AvatarService {
  static SupabaseClient get _sb => Supabase.instance.client;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static final ValueNotifier<String> currentAvatarUrl = ValueNotifier<String>('');

  static const List<String> _avatarStyles = [
    'avataaars', 'adventurer', 'adventurer-neutral', 'big-ears',
    'big-ears-neutral', 'big-smile', 'bottts', 'bottts-neutral',
    'croodles', 'croodles-neutral', 'fun-emoji', 'icons', 'identicon',
    'initials', 'lorelei', 'lorelei-neutral', 'micah', 'miniavs',
    'notionists', 'notionists-neutral', 'open-peeps', 'personas',
    'pixel-art', 'pixel-art-neutral', 'shapes', 'thumbs',
  ];

  static Future<void> initialize() async {}

  static Future<void> loadAvatar() async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final row = await _sb
          .from('users')
          .select('avatarUrl')
          .eq('id', uid)
          .maybeSingle();

      final savedUrl = row?['avatarUrl'] as String?;
      if (savedUrl != null && savedUrl.isNotEmpty) {
        currentAvatarUrl.value = savedUrl;
        return;
      }
    } catch (e) {
      debugPrint('Error loading avatar: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    final savedAvatar = prefs.getString('user_avatar');
    if (savedAvatar != null && savedAvatar.isNotEmpty) {
      currentAvatarUrl.value = savedAvatar;
    } else {
      await generateRandomAvatar();
    }
  }

  static Future<void> generateRandomAvatar() async {
    final style = _avatarStyles[DateTime.now().millisecondsSinceEpoch % _avatarStyles.length];
    final seed  = DateTime.now().millisecondsSinceEpoch.toString();
    await saveAvatar('https://api.dicebear.com/7.x/$style/png?seed=$seed');
  }

  static Future<void> saveAvatar(String avatarUrl) async {
    currentAvatarUrl.value = avatarUrl;

    final uid = _uid;
    if (uid != null) {
      try {
        await _sb.from('users').update({
          'avatarUrl':  avatarUrl,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', uid);
      } catch (e) {
        debugPrint('Error saving avatar: $e');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_avatar', avatarUrl);
  }

  static Future<String> getAvatarForUser(String userId, String name) async {
    try {
      final row = await _sb
          .from('users')
          .select('avatarUrl')
          .eq('id', userId)
          .maybeSingle();
      final url = row?['avatarUrl'] as String?;
      if (url != null && url.isNotEmpty) return url;
    } catch (_) {}
    return 'https://api.dicebear.com/7.x/initials/png?seed=${Uri.encodeComponent(name)}&backgroundColor=transparent';
  }

  static String getAvatarUrlSync(String name) {
    return 'https://api.dicebear.com/7.x/initials/png?seed=${Uri.encodeComponent(name)}&backgroundColor=transparent';
  }
}
