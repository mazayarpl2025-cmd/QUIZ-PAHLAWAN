import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/ThemeData.dart';
import 'package:flutter_application_1/services/achievement_service.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login.dart';
import 'SignUp.dart';
import 'homepage.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/quiz_progress_service.dart';
import 'services/theme_store_service.dart';
import 'services/homepage_quiz_service.dart';
import 'services/supabase_service.dart';
import 'models/theme_model.dart';
import 'services/achievement_page.dart';
import 'leaderboard.dart';
import 'profil.dart';
import 'riwayat.dart';
import 'setting.dart';
import 'score_service.dart' as score_service;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Supabase
  try {
    await Supabase.initialize(
      url:     'https://mttyclfloccfcesxtzxt.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im10dHljbGZsb2NjZmNlc3h0enh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk4ODIwMjksImV4cCI6MjA5NTQ1ODAyOX0.chRKDBH6zhMSQJoS_6t944mXP8GPv7v0NPPXBm_6XQE',
    );
    debugPrint('✅ Supabase initialized');
  } catch (e) {
    debugPrint('❌ Supabase init error: $e');
  }

  // 2. Firebase (Auth only — Firestore no longer needed)
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    debugPrint('✅ Firebase initialized');
  } catch (e) {
    debugPrint('❌ Firebase init error: $e');
  }

  if (kIsWeb) {
    try {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    } catch (_) {}
  }

  // 3. Services
  ThemeService.init();
  await ThemeStoreService.initialize();
  if (!AuthService.isLoggedIn) QuizProgressService.initialize();

  // 4. Initial data
  await HomepageQuizService.loadPackages();
  score_service.ScoreService.listenToLeaderboard();
  await score_service.ScoreService.loadAllUsers();
  // Setelah login sukses, panggil
await AchievementService.loadFromSupabase();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppTheme?>(
      valueListenable: ThemeStoreService.currentTheme,
      builder: (context, appTheme, _) {
        final themeData = ThemeStoreService.activeThemeData;
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Quiz Pahlawan Indonesia',
          theme: themeData,
          darkTheme: themeData,
          themeMode: ThemeMode.light,
          defaultTransition: Transition.fade,
          transitionDuration: const Duration(milliseconds: 300),
          initialRoute: '/',
          getPages: [
            GetPage(name: '/',            page: () => const SplashScreen()),
            GetPage(name: '/login',       page: () => const LoginPage()),
            GetPage(name: '/signup',      page: () => const SignUpPage()),
            GetPage(name: '/home',        page: () => const HomePage()),
            GetPage(name: '/profile',     page: () => const ProfilePage()),
            GetPage(name: '/settings',    page: () => const SettingsPage()),
            GetPage(name: '/achievement', page: () => const AchievementPage()),
            GetPage(name: '/leaderboard', page: () => const LeaderBoard()),
            GetPage(name: '/riwayat',     page: () => const RiwayatPage()),
          ],
        );
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(seconds: 2), vsync: this);
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    try {
      final current = AuthService.currentUser ??
          await AuthService.userChanges.first.timeout(
            const Duration(seconds: 5),
            onTimeout: () => null,
          );
      if (current != null) {
        await AuthService.refreshAdminStatus();
        await score_service.ScoreService.loadAllUsers();
        Get.offAllNamed('/home');
      } else {
        Get.offAllNamed('/login');
      }
    } catch (e) {
      debugPrint('❌ Login check error: $e');
      Get.offAllNamed('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: Image.asset(
                'assets/logo splashscreen.png',
                width: 260,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.history_edu, size: 100, color: Colors.amber),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


