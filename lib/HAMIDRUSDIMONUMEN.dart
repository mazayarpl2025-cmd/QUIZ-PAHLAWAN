import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'quizpatunghamidrusdi.dart';

class HamidRusdiMonumenPage extends StatelessWidget {
  final int currentLevel;
  
  const HamidRusdiMonumenPage({super.key, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
    final backgroundRed = Theme.of(context).scaffoldBackgroundColor;
    final cardRed = Theme.of(context).cardColor;

    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: backgroundRed,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Material(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Get.back(),
                        borderRadius: BorderRadius.circular(14),
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.chevron_left_rounded, size: 26),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      Text(
                        'PATUNG HAMID RUSDI',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          color: cardRed,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: theme.shadowColor
                                  .withOpacity(isDark ? 0.3 : 0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          'Monumen Hamid Rusdi berada di kompleks Terminal Hamid Rusdi, Kelurahan Purwantoro, Kecamatan Blimbing. Monumen ini berupa patung dada Letnan Kolonel Infanteri Hamid Rusdi, pahlawan nasional asal Malang.\n\n'
                          'Hamid Rusdi lahir di Malang tahun 1911 dan gugur pada 8 Maret 1949 di Desa Wonokoyo, Malang. Ia dikenal sebagai komandan gerilya yang gigih melawan Belanda dan berperan penting dalam penumpasan PKI di Malang Selatan tahun 1948.\n\n'
                          'Atas jasa-jasanya, namanya diabadikan sebagai nama jalan, terminal, dan bumi perkemahan di Malang. Monumen ini menghormati kontribusinya dalam mempertahankan kemerdekaan Indonesia di wilayah Malang Raya.',
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.65,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.to(() => QuizPatungHamidRusdiPage(currentLevel: currentLevel));
                          },
                          child: const Text(
                            'AMBIL QUIZ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}