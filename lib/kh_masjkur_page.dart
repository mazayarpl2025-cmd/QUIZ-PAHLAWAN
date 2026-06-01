import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'quizkhmasjkur.dart';

class KhMasjkurPage extends StatelessWidget {
  final int currentLevel;

  const KhMasjkurPage({super.key, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;

    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: background,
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
                      SizedBox(
                        width: double.infinity,
                        height: 120,
                        child: Image.asset(
                          'assets/Group 109.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'K.H. MASJKUR',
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
                          color: cardColor,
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
                          'K.H. Masjkur adalah tokoh ulama dan pejuang dari Jawa Timur yang dikenal memimpin laskar santri dalam mempertahankan kemerdekaan. Ia aktif menggerakkan semangat kebangsaan dengan landasan nilai-nilai Islam dan perjuangan untuk NKRI.\n\n'
                          'Dalam perjuangan, ia dikaitkan dengan pembentukan serta pembinaan laskar Hizbullah dan keterlibatan dalam peristiwa-peristiwa besar di masa revolusi. Semboyan “Hubbul wathan minal iman” (cinta tanah air sebagian dari iman) sering disebut sebagai nilai yang menguatkan semangat perjuangannya.\n\n'
                          'Halaman ini menjadi pengantar sebelum Anda mengerjakan quiz K.H. Masjkur.',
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
                            Get.to(() => QuizKhMasjkurPage(
                                  currentLevel: currentLevel,
                                ));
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

