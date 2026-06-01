import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'quizhamidrusdi.dart';  // Make sure this file exists

class HamidRusdiPage extends StatelessWidget {
  final int currentLevel;
  
  const HamidRusdiPage({super.key, required this.currentLevel});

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
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(children: [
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
              ]),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(children: [
                  SizedBox(width: double.infinity, height: 120, child: Image.asset('assets/Group 109.png', fit: BoxFit.contain)),
                  const SizedBox(height: 28),
                  Text(
                    'HAMID RUSDI',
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                    decoration: BoxDecoration(
                      color: cardRed,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: theme.shadowColor.withOpacity(isDark ? 0.3 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Hamid Rusdi adalah seorang pahlawan kemerdekaan dari Malang yang lahir pada tahun 1911. Sejak remaja, ia aktif di organisasi pemuda Nahdlatul Ulama yang menumbuhkan jiwa nasionalismenya.\n\n'
                      'Pada tahun 1943, ia dilatih oleh Jepang dan setelah itu bergabung dengan TNI, dengan karier yang menanjak hingga berpangkat letnan kolonel. Hamid Roesdi dikenal memimpin pasukan dalam perang gerilya melawan Belanda dan menumpas gerakan PKI di Malang Selatan.\n\n'
                      'Ia gugur sebagai bunga bangsa pada 8 Maret 1949 di usia 38 tahun, setelah ditembak oleh pasukan Belanda di Wonokoyo, Malang. Namanya kini diabadikan sebagai nama jalan, terminal, dan bumi perkemahan di Kota Malang.',
                      textAlign: TextAlign.justify,
                      style: TextStyle(fontSize: 14, height: 1.65, color: textColor),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.to(() => QuizHamidRusdiPage(currentLevel: currentLevel));
                      },
                      child: const Text('AMBIL QUIZ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}