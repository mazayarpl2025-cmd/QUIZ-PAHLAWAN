import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'editProfile.dart';
import 'riwayat.dart';
import 'profile_avatar_service.dart';
import 'services/profile_service.dart';
import 'avatar_selection_page.dart';
import 'services/quiz_progress_service.dart';
import 'score_service.dart';
import 'services/notification_service.dart';
import 'services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isAdmin = false;
  bool _checkingAdmin = true;

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    final isAdmin = await AuthService.checkAdminStatus();
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
        _checkingAdmin = false;
      });
    }
  }

Future<void> _openAdminDashboard() async {
  // Sesuaikan port dengan yang tampil di terminal Firebase Emulator
  final uri = Uri.parse('http://127.0.0.1:5000');
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && mounted) {
    NotificationService.showError(
      'Pastikan Firebase Emulator sudah dijalankan.\nPort: 5002',
    );
  }
}

  void _changeAvatar() async {
    final result = await Get.to(() => const AvatarSelectionPage());
    if (result == true) {
      setState(() {});
      NotificationService.showSuccess('Profile picture updated!');
    }
  }

  void _resetProgress() async {
    Get.dialog(
      AlertDialog(
        title: const Text('Reset Progress'),
        content: const Text('Are you sure you want to reset all quiz progress to Level 1? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await QuizProgressService.forceResetAllProgress();
              ScoreService.score.value = 0;
              NotificationService.showWarning('All progress has been reset to Level 1');
              setState(() {});
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.textTheme.bodyLarge?.color ??
        (isDark ? Colors.white : Colors.black87);
    final subTextColor = theme.textTheme.bodySmall?.color ??
        (isDark ? Colors.white70 : Colors.black54);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 35, 20, 20),
          child: ValueListenableBuilder<String>(
            valueListenable: ProfileService.userName,
            builder: (context, userName, _) {
              final userEmail = ProfileService.userEmail.value;
              final userBirthDate = ProfileService.userBirthDate.value;
              return Column(children: [
              ProfileAvatar(
                radius: 45,
                imageUrl: ProfileAvatarService.currentUserAvatarUrl,
                fallbackColor: theme.cardColor,
                name: userName,
              ),
              const SizedBox(height: 8),
              Text(userName,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textColor)),
              Text('#12345', style: TextStyle(color: subTextColor)),
              const SizedBox(height: 14),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                onPressed: () async {
                  final result = await Get.to(() => EditProfilePage(
                        currentName: userName,
                        currentEmail: userEmail,
                        currentBirthDate: userBirthDate,
                      ));
                  if (result != null) {
                    setState(() {});
                    NotificationService.showSuccess('Profile updated successfully!');
                  }
                },
                child: const Text('Edit Profile'),
              ),
              
              const SizedBox(height: 12),
              
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _changeAvatar,
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Change Avatar'),
              ),
              
              const SizedBox(height: 20),
              Divider(color: subTextColor.withOpacity(0.5)),
              
              _menuItem(context, Icons.history_rounded, 'Riwayat', cardColor, textColor, subTextColor),
              _menuItem(context, Icons.refresh_rounded, 'Reset Progress', cardColor, textColor, subTextColor, isDanger: true, onTap: _resetProgress),
              _menuItem(context, Icons.info_rounded, 'Information', cardColor, textColor, subTextColor),

              if (!_checkingAdmin && _isAdmin)
                Card(
                  color: Colors.deepPurple.withOpacity(0.15),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.deepPurple.withOpacity(0.5)),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.deepPurple,
                        size: 22,
                      ),
                    ),
                    title: const Text(
                      'Admin Dashboard',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Buka panel admin di browser (tab baru)',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'WEB',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: _openAdminDashboard,
                  ),
                ),

              _menuItem(context, Icons.logout_rounded, 'Log Out', cardColor, textColor, subTextColor, isDanger: true),
            ]);
            },
          ),
        ),
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title,
      Color cardColor, Color textColor, Color subTextColor, 
      {bool isDanger = false, VoidCallback? onTap}) {
    final color = isDanger ? Colors.red.shade400 : textColor;
    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: color, size: 22),
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
        trailing: Icon(Icons.chevron_right_rounded, color: subTextColor),
        onTap: () {
          if (title == 'Riwayat') {
            Get.to(() => const RiwayatPage());
          } else if (title == 'Log Out') {
            _showLogoutDialog();
          } else if (title == 'Information') {
            _showInfoDialog(context);
          } else if (title == 'Reset Progress' && onTap != null) {
            onTap();
          }
        },
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Get.back();
              await AuthService.logout();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ya, keluar'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showInfoDialog(BuildContext context) {
    final theme = Theme.of(context);
    Get.dialog(
      AlertDialog(
        title: const Text('Informasi Aplikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                Theme.of(context).brightness == Brightness.light
                    ? 'assets/logo.lightmode.png'
                    : 'assets/logo.png',
                height: 60,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Quiz Pahlawan Indonesia', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Version 1.0.0', style: TextStyle(color: theme.textTheme.bodySmall?.color), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text('Aplikasi pembelajaran interaktif tentang pahlawan nasional dan monumen bersejarah di Indonesia.', style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Tutup')),
        ],
      ),
    );
  }
}