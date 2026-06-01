import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/theme_model.dart';
import 'package:get/get.dart';
import 'riwayat.dart';
import 'pages/theme_shop_page.dart';
import 'services/theme_store_service.dart';
import 'services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    ThemeStoreService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyMedium?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SizedBox(height: 16),
          
          // Theme Store Section
          _sectionTitle('Tema & Tampilan', context),
          ValueListenableBuilder<AppTheme?>(
            valueListenable: ThemeStoreService.currentTheme,
            builder: (context, currentTheme, _) {
              return ListTile(
                leading: const Icon(Icons.palette),
                title: Text('Theme Store', style: TextStyle(color: textColor)),
                subtitle: Text(
                  currentTheme?.name ?? 'Default Light',
                  style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Get.to(() => const ThemeShopPage())?.then((_) {
                    setState(() {});
                  });
                },
              );
            },
          ),
          
          // Dark mode toggle
          _sectionTitle('Tampilan', context),
          ValueListenableBuilder<AppTheme?>(
            valueListenable: ThemeStoreService.currentTheme,
            builder: (context, currentTheme, _) {
              final isDark =
                  currentTheme?.brightness == Brightness.dark;
              return ListTile(
                leading: const Icon(Icons.dark_mode),
                title: Text('Mode Gelap', style: TextStyle(color: textColor)),
                subtitle: Text(
                  'Gelap/Terang (Default)',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                trailing: Switch(
                  value: isDark,
                  onChanged: (dark) async {
                    await ThemeStoreService.equipTheme(
                      dark ? 'default_dark' : 'default_light',
                    );
                    setState(() {});
                  },
                ),
              );
            },
          ),
          
          const Divider(),
          
          // Account Section
          _sectionTitle('Akun', context),
          _menuItem(
            context, 
            Icons.history_rounded, 
            'Riwayat',
            onTap: () {
              Get.to(() => const RiwayatPage());
            },
          ),
          _menuItem(
            context, 
            Icons.security_rounded, 
            'Keamanan',
            onTap: () {
              Get.snackbar(
                'Info',
                'Fitur keamanan akan segera hadir',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          _menuItem(
            context, 
            Icons.location_on_rounded, 
            'Aktivitas Login',
            onTap: () {
              Get.snackbar(
                'Info',
                'Fitur aktivitas login akan segera hadir',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
          
          const Divider(),
          
          // Other Section
          _sectionTitle('Lainnya', context),
          _menuItem(
            context, 
            Icons.info_outline_rounded, 
            'Tentang Aplikasi',
            onTap: () {
              _showAboutDialog(context);
            },
          ),
          _menuItem(
            context, 
            Icons.help_outline_rounded, 
            'Bantuan',
            onTap: () {
              _showHelpDialog(context);
            },
          ),
          _menuItem(
            context, 
            Icons.logout_rounded, 
            'Keluar', 
            isDanger: true, 
            onTap: () {
              _showLogoutDialog();
            },
          ),
          
          const SizedBox(height: 24),
          
          // Version info
          Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(), 
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Get.back(); // Close dialog
              await AuthService.logout(); // Call logout method with parentheses
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showAboutDialog(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tentang Aplikasi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  Theme.of(context).brightness == Brightness.light
                      ? 'assets/logo.lightmode.png'
                      : 'assets/logo.png',
                  height: 80,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Quiz Pahlawan Indonesia',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Aplikasi pembelajaran interaktif tentang pahlawan nasional dan monumen bersejarah di Indonesia.',
                style: TextStyle(color: theme.textTheme.bodySmall?.color),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                '📚 Fitur:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text('• Quiz interaktif 3 level'),
              const Text('• Leaderboard nasional'),
              const Text('• Achievement system'),
              const Text('• Theme store'),
              const Text('• Riwayat belajar'),
              const SizedBox(height: 8),
              Text(
                '🎯 Tujuan:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text('Meningkatkan literasi sejarah generasi muda Indonesia'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Bantuan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpItem(
                '❓ Bagaimana cara naik level?',
                'Dapatkan skor 100% pada quiz untuk naik ke level berikutnya.',
                theme,
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                '⭐ Bagaimana mendapatkan poin?',
                'Setiap jawaban benar memberikan 100 poin. Poin bisa digunakan untuk membeli tema di Theme Store.',
                theme,
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                '🏆 Apa itu achievement?',
                'Achievement terbuka ketika Anda menyelesaikan level 3 pada suatu quiz dengan skor sempurna.',
                theme,
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                '🎨 Cara mengganti tema?',
                'Klik "Theme Store" di menu Pengaturan, pilih tema favorit, lalu klik "Equip".',
                theme,
              ),
              const SizedBox(height: 12),
              _buildHelpItem(
                '📜 Cara melihat riwayat?',
                'Riwayat quiz tersimpan otomatis dan bisa dilihat di menu "Riwayat" pada halaman Profil.',
                theme,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(String question, String answer, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          answer,
          style: TextStyle(
            fontSize: 12,
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  Widget _menuItem(
    BuildContext context,
    IconData icon,
    String title, {
    bool isDanger = false,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final color = isDanger ? Colors.red.shade400 : theme.textTheme.bodyLarge?.color;
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
      trailing: Icon(Icons.chevron_right_rounded, color: theme.textTheme.bodySmall?.color),
      onTap: onTap,
    );
  }

  Widget _sectionTitle(String title, BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.textTheme.bodySmall?.color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}