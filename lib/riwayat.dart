// lib/riwayat.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'history_service.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final headerColor = theme.appBarTheme.foregroundColor ?? theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(Icons.arrow_back_ios_new, color: headerColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Riwayat',
                    style: GoogleFonts.poppins(
                      color: headerColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder<List<HistoryEntry>>(
                valueListenable: HistoryService.entries,
                builder: (context, entries, _) {
                  if (entries.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 64,
                            color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada riwayat',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Selesaikan quiz untuk melihat riwayat di sini',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final e = entries[index];
                      return _HistoryCard(entry: e, cardColor: cardColor, theme: theme);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final HistoryEntry entry;
  final Color cardColor;
  final ThemeData theme;

  const _HistoryCard({
    required this.entry,
    required this.cardColor,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final subColor = theme.textTheme.bodySmall?.color ?? Colors.black54;

    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.quizTitle,
                  style: GoogleFonts.poppins(
                    color: titleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry.levelLabel,
                  style: GoogleFonts.poppins(color: subColor, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.heroName,
                  style: GoogleFonts.poppins(color: subColor, fontSize: 12),
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: subColor),
                    const SizedBox(width: 4),
                    Text(
                      entry.timeString,
                      style: GoogleFonts.poppins(color: subColor, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 0,
            child: Image.asset(
              entry.imagePath,
              height: 100,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(height: 100, width: 80),
            ),
          ),
        ],
      ),
    );
  }
}