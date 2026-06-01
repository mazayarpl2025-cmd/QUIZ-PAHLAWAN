import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class HeroDashboardPage extends StatelessWidget {
  const HeroDashboardPage({super.key});

  final List<Map<String, dynamic>> heroes = const [
    {
      'name': 'K.H Masjkur',
      'asset': 'assets/khmasjur.png',
      'description': 'Ulama dan pejuang kemerdekaan dari Malang',
      'totalLevels': 1,
    },
    {
      'name': 'Abdul Manan Wijaya',
      'asset': 'assets/abdulmananwijaya.png',
      'description': 'Pahlawan nasional dari Malang',
      'totalLevels': 1,
    },
    {
      'name': 'Hamid Rusdi',
      'asset': 'assets/hamidrusdi.png',
      'description': 'Pejuang kemerdekaan asli Malang',
      'totalLevels': 3,
    },
    {
      'name': 'Abdul Gani',
      'asset': 'assets/abdulgani.png',
      'description': 'Pahlawan revolusi Indonesia',
      'totalLevels': 1,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Pahlawan Malang',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: heroes.length,
        itemBuilder: (context, index) {
          final hero = heroes[index];
          return _HeroCard(
            name: hero['name'] as String,
            assetPath: hero['asset'] as String,
            description: hero['description'] as String,
            totalLevels: hero['totalLevels'] as int,
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String name;
  final String assetPath;
  final String description;
  final int totalLevels;

  const _HeroCard({
    required this.name,
    required this.assetPath,
    required this.description,
    required this.totalLevels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: () {
        // Navigasi ke quiz berdasarkan nama hero
        if (name.contains('Masjkur')) {
          Get.toNamed('/quiz-kh-masjkur');
        } else if (name.contains('Hamid')) {
          Get.toNamed('/quiz-hamid-rusdi');
        } else if (name.contains('Abdul Manan')) {
          Get.toNamed('/quiz-abdul-manan');
        } else if (name.contains('Abdul Gani')) {
          Get.toNamed('/quiz-abdul-gani');
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Hero
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Image.asset(
                assetPath,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 150,
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    size: 60,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            
            // Info Hero
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Level indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          size: 14,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Level 1 / $totalLevels',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tombol Mulai Quiz
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigasi ke quiz berdasarkan nama hero
                        if (name.contains('Masjkur')) {
                          Get.toNamed('/quiz-kh-masjkur');
                        } else if (name.contains('Hamid')) {
                          Get.toNamed('/quiz-hamid-rusdi');
                        } else if (name.contains('Abdul Manan')) {
                          Get.toNamed('/quiz-abdul-manan');
                        } else if (name.contains('Abdul Gani')) {
                          Get.toNamed('/quiz-abdul-gani');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'Mulai Quiz',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}