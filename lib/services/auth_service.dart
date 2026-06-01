import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'profile_service.dart';
import '../score_service.dart';
import 'quiz_progress_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static SupabaseClient get _sb   => Supabase.instance.client;

  static final ValueNotifier<bool> isAdminNotifier  = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> isCheckingAdmin  = ValueNotifier<bool>(true);

  static const List<String> _adminEmails = [
    'mazayaannabidah@gmail.com',
    'mazayarpl2025@gmail.com',
  ];

  static Stream<User?> get userChanges => _auth.authStateChanges();
  static User? get currentUser         => _auth.currentUser;
  static bool  get isLoggedIn          => _auth.currentUser != null;
  static bool  get isAdmin             => isAdminNotifier.value;

  // ── Admin check via Supabase ─────────────────────────────────────────────
  static Future<bool> checkAdminStatus() async {
    final user = _auth.currentUser;
    if (user == null) {
      isAdminNotifier.value = false;
      isCheckingAdmin.value = false;
      return false;
    }

    try {
      final isSpecialAdmin = _adminEmails.contains(user.email);

      final row = await _sb
          .from('users')
          .select('isAdmin, role')
          .eq('id', user.uid)
          .maybeSingle();

      final isAdminInSupabase = row?['isAdmin'] == true || row?['role'] == 'admin';
      final isValidAdmin = isAdminInSupabase || isSpecialAdmin;
      isAdminNotifier.value = isValidAdmin;

      if (isSpecialAdmin && !isAdminInSupabase) {
        await _sb.from('users').upsert({
          'id':         user.uid,
          'isAdmin':    true,
          'role':       'admin',
          'email':      user.email,
          'name':       user.displayName ?? 'Admin',
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      return isValidAdmin;
    } catch (e) {
      debugPrint('Error checking admin status: $e');
      isAdminNotifier.value = false;
      return false;
    } finally {
      isCheckingAdmin.value = false;
    }
  }

  static Future<void> refreshAdminStatus() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final row = await _sb
          .from('users')
          .select('role, isAdmin')
          .eq('id', user.uid)
          .maybeSingle();
      isAdminNotifier.value = row?['role'] == 'admin' || row?['isAdmin'] == true;
    } catch (e) {
      debugPrint('Error refreshing admin status: $e');
    }
  }

  // ── Email Registration ───────────────────────────────────────────────────
  static Future<User?> registerWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      Get.snackbar('Info', 'Mendaftarkan akun...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2));

      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      final user = cred.user;

      if (user != null) {
        await Future.delayed(const Duration(milliseconds: 500));
        await user.updateDisplayName(name);
        await user.reload();

        final isSpecialAdmin = _adminEmails.contains(email.trim());

        await _sb.from('users').insert({
          'id':                 user.uid,
          'name':               name,
          'email':              email.trim(),
          'avatarUrl':          '',
          'total_score':        0,
          'totalScore':         0,
          'total_levels':       1,
          'total_achievements': 0,
          'birthDate':          '',
          'role':               isSpecialAdmin ? 'admin' : 'user',
          'isAdmin':            isSpecialAdmin,
          'created_at':         DateTime.now().toIso8601String(),
          'lastLogin':          DateTime.now().toIso8601String(),
        });

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name',  name);
        await prefs.setString('user_email', email.trim());
        await prefs.setString('user_uid',   user.uid);

        ProfileService.userName.value   = name;
        ProfileService.userEmail.value  = email.trim();
        ProfileService.userId.value     = user.uid;
        ProfileService.isLoggedIn.value = true;

        await checkAdminStatus();

        Get.snackbar('Berhasil', 'Akun berhasil dibuat! Selamat datang $name!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);

        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _authError(e.code, e.message),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3));
      return null;
    } catch (e) {
      Get.snackbar('Error', 'Registrasi gagal: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return null;
    }
  }

  // ── Email Login ──────────────────────────────────────────────────────────
  static Future<User?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      Get.snackbar('Info', 'Memproses login...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2));

      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      final user = cred.user;

      if (user != null) {
        await _loadUserAfterLogin(user);
        await checkAdminStatus();
        Get.snackbar('Berhasil', 'Login berhasil!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _authError(e.code, e.message),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3));
      return null;
    } catch (e) {
      Get.snackbar('Error', 'Login gagal: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return null;
    }
  }

  // ── Google Sign In ───────────────────────────────────────────────────────
  // FIX 1: removed `dynamic GoogleAuthProvider` parameter — use the imported class directly
  static Future<User?> signInWithGoogle() async {
    try {
      Get.snackbar('Info', 'Menghubungkan ke Google...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2));

      UserCredential cred;
      if (kIsWeb) {
        // FIX 2: GoogleAuthProvider now refers to the imported firebase_auth class
        final provider = GoogleAuthProvider()
          ..addScope('email')
          ..addScope('profile')
          ..setCustomParameters({'prompt': 'select_account'});
        cred = await _auth.signInWithPopup(provider);
      } else {
        final gs = GoogleSignIn(scopes: ['email', 'profile']);
        await gs.signOut();
        final googleUser = await gs.signIn();
        if (googleUser == null) {
          Get.snackbar('Info', 'Google Sign-In dibatalkan',
              snackPosition: SnackPosition.BOTTOM);
          return null;
        }
        final googleAuth = await googleUser.authentication;
        cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        ));
      }

      final user = cred.user;
      if (user != null) {
        await _sb.from('users').upsert({
          'id':          user.uid,
          'email':       user.email,
          'name':        user.displayName ?? 'User',
          'avatarUrl':   user.photoURL ?? '',
          'lastLogin':   DateTime.now().toIso8601String(),
          'updated_at':  DateTime.now().toIso8601String(),
        }, onConflict: 'id', ignoreDuplicates: false);

        await _loadUserAfterLogin(user);
        await checkAdminStatus();
        Get.snackbar('Berhasil', 'Login dengan Google berhasil!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        return user;
      }
      return null;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      Get.snackbar('Error', 'Google Sign-In gagal: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return null;
    }
  }

  // ── Facebook Sign In ─────────────────────────────────────────────────────
  // FIX 3: removed `dynamic FacebookAuthProvider` parameter — use the imported class directly
  static Future<User?> signInWithFacebook() async {
    try {
      Get.snackbar('Info', 'Menghubungkan ke Facebook...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2));

      final result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.cancelled) {
        Get.snackbar('Info', 'Login dibatalkan',
            snackPosition: SnackPosition.BOTTOM);
        return null;
      }
      if (result.status != LoginStatus.success || result.accessToken == null) {
        Get.snackbar('Error', 'Facebook login gagal: ${result.message}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        return null;
      }

      // FIX 4: FacebookAuthProvider now refers to the imported firebase_auth class
      final cred = await _auth.signInWithCredential(
          FacebookAuthProvider.credential(result.accessToken!.tokenString));
      final user = cred.user;

      if (user != null) {
        await _sb.from('users').upsert({
          'id':         user.uid,
          'email':      user.email,
          'name':       user.displayName ?? 'User',
          'avatarUrl':  user.photoURL ?? '',
          'lastLogin':  DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'id', ignoreDuplicates: false);

        await _loadUserAfterLogin(user);
        await checkAdminStatus();
        Get.snackbar('Berhasil', 'Login dengan Facebook berhasil!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        return user;
      }
      return null;
    } catch (e) {
      Get.snackbar('Error', 'Facebook Sign-In gagal: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return null;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    try {
      ScoreService.dispose();
      ScoreService.score.value = 0;
      ScoreService.leaderboardUsers.value = [];
      QuizProgressService.progress.value = [];
      isAdminNotifier.value = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await ProfileService.clearUserData();

      try { await GoogleSignIn().signOut(); } catch (_) {}
      try { await FacebookAuth.instance.logOut(); } catch (_) {}
      await _auth.signOut();

      Get.offAllNamed('/login');
      Get.snackbar('Berhasil', 'Logout berhasil',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Logout gagal: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  // ── After login helper ────────────────────────────────────────────────────
  static Future<void> _loadUserAfterLogin(User user) async {
    try {
      QuizProgressService.progress.value = [];
      ScoreService.score.value = 0;
      ScoreService.leaderboardUsers.value = [];

      final row = await _sb
          .from('users')
          .select('name')
          .eq('id', user.uid)
          .maybeSingle();

      final name = row?['name'] ??
          user.displayName ??
          user.email?.split('@')[0] ??
          'User';

      ProfileService.userName.value   = name;
      ProfileService.userEmail.value  = user.email ?? '';
      // FIX 5: was `user.id` — correct property is `user.uid`
      ProfileService.userId.value     = user.uid;
      ProfileService.isLoggedIn.value = true;

      await ScoreService.loadUserScore();
      await QuizProgressService.loadProgressFromSupabase(); // FIX 6: renamed from Firestore
      await ScoreService.loadAllUsers();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name',  name);
      await prefs.setString('user_email', user.email ?? '');
      // FIX 7: was `user.id` — correct property is `user.uid`
      await prefs.setString('user_uid',   user.uid);
    } catch (e) {
      debugPrint('Error loading user after login: $e');
    }
  }

  // ── Error messages ────────────────────────────────────────────────────────
  static String _authError(String code, String? message) {
    switch (code) {
      case 'email-already-in-use':   return 'Email sudah terdaftar';
      case 'invalid-email':          return 'Email tidak valid';
      case 'weak-password':          return 'Password terlalu lemah (minimal 6 karakter)';
      case 'user-not-found':         return 'Email tidak terdaftar';
      case 'wrong-password':         return 'Password salah';
      case 'user-disabled':          return 'Akun dinonaktifkan';
      case 'too-many-requests':      return 'Terlalu banyak percobaan. Coba lagi nanti';
      case 'network-request-failed': return 'Koneksi internet bermasalah';
      default:                       return message ?? 'Autentikasi gagal';
    }
  }

  static Future<void> initGoogleSignIn() async {}
}

// FIX 8: removed the broken recursive extension entirely.
// `user.updatePassword(newPassword)` from firebase_auth already exists on User —
// call it directly wherever you need it. No extension needed.