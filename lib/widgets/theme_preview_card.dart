// lib/widgets/theme_preview_card.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/theme_model.dart';
import '../services/theme_store_service.dart';
import '../services/auth_service.dart'; // ← tambah import

class ThemePreviewCard extends StatelessWidget {
  final AppTheme theme;
  final VoidCallback? onThemeChanged;

  const ThemePreviewCard({
    super.key,
    required this.theme,
    this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isEquipped = theme.isEquipped;
    final isPurchased = theme.isPurchased;
    final isFree = theme.category == ThemeCategory.free;
    final isAdmin = AuthService.isAdmin; // ← cek admin

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isEquipped
            ? BorderSide(color: theme.primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: theme.cardColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview section
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: theme.backgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Stack(
                children: [
                  // Sample UI preview
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: theme.primaryColor,
                              child: Icon(Icons.person,
                                  color: theme.cardColor, size: 16),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 6,
                                    width: 60,
                                    color: theme.textColor.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 3),
                                  Container(
                                    height: 5,
                                    width: 40,
                                    color: theme.subTextColor.withOpacity(0.5),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 18,
                              width: 40,
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 32,
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 6),
                              Icon(Icons.search,
                                  color: theme.subTextColor, size: 14),
                              const SizedBox(width: 6),
                              Container(
                                height: 5,
                                width: 80,
                                color: theme.subTextColor.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Equipped badge
                  if (isEquipped)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle,
                                color: Colors.white, size: 10),
                            SizedBox(width: 2),
                            Text(
                              'Dipasang',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 9),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(theme.previewIcon,
                          color: theme.primaryColor, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          theme.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: theme.textColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      // Tampilkan harga hanya kalau bukan admin dan belum dibeli
                      if (!isFree && !isPurchased && !isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star,
                                  size: 12, color: Colors.white),
                              const SizedBox(width: 2),
                              Text(
                                '${theme.price}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (isFree)
                        const Chip(
                          label: Text('GRATIS',
                              style: TextStyle(fontSize: 10)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        )
                      else if (isPurchased)
                        Chip(
                          label: Text(
                            // Admin: tampilkan label "ADMIN" di owned tab
                            isAdmin && theme.category == ThemeCategory.premium
                                ? 'ADMIN'
                                : 'DIMILIKI',
                            style: const TextStyle(fontSize: 10),
                          ),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: isAdmin &&
                                  theme.category == ThemeCategory.premium
                              ? Colors.deepPurple.withOpacity(0.2)
                              : Colors.green.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: isAdmin &&
                                    theme.category == ThemeCategory.premium
                                ? Colors.deepPurple
                                : Colors.green,
                          ),
                        )
                      else
                        Chip(
                          label: const Text('PREMIUM',
                              style: TextStyle(fontSize: 10)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          backgroundColor: Colors.amber.withOpacity(0.2),
                          labelStyle:
                              const TextStyle(color: Colors.amber),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!isPurchased) {
                          final success = await ThemeStoreService
                              .purchaseTheme(theme.id);
                          if (success) {
                            Get.snackbar(
                              'Berhasil!',
                              'Tema ${theme.name} berhasil ${isAdmin ? "diakses" : "dibeli"}!',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                            );
                            onThemeChanged?.call();
                          } else {
                            Get.snackbar(
                              'Koin Tidak Cukup!',
                              'Kamu butuh ${theme.price} koin untuk membeli tema ini',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        } else if (!isEquipped) {
                          await ThemeStoreService.equipTheme(theme.id);
                          Get.snackbar(
                            'Tema Terpasang!',
                            'Tema ${theme.name} sekarang aktif',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );
                          onThemeChanged?.call();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isEquipped
                            ? Colors.grey
                            : (isPurchased
                                ? theme.primaryColor
                                : Colors.amber),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        isEquipped
                            ? 'Terpasang ✓'
                            : (isPurchased
                                ? 'Pasang'
                                // Admin: tombol "Akses" bukan "Beli X koin"
                                : (isAdmin
                                    ? 'Akses Gratis'
                                    : 'Beli ${theme.price} koin')),
                        style: const TextStyle(fontSize: 12),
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

extension on AppTheme {
  IconData? get previewIcon => null;
}
