import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/achievement_service.dart';
import 'package:get/get.dart';
import 'profil.dart';
import 'leaderboard.dart';
import 'services/achievement_page.dart';
import 'setting.dart';
import 'score_service.dart';
import 'package_detail_page.dart';
import 'profile_avatar_service.dart';
import 'services/profile_service.dart';
import 'services/quiz_progress_service.dart';
import 'search_history_service.dart';
import 'services/avatar_service.dart';
import 'services/homepage_quiz_service.dart';
import 'models/homepage_quiz_package.dart';
import 'package_detail_page.dart'
    hide PackageDetailPage; // Import halaman detail package

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 2;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchHistory = false;

  @override
  void initState() {
    super.initState();
    SearchHistoryService.loadHistory();
    HomepageQuizService.loadPackages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScoreService.loadUserScore();
      AchievementService.loadFromSupabase();
      ScoreService.loadAllUsers();
      HomepageQuizService.loadPackages();
    });

    _searchFocusNode.addListener(() {
      setState(() {
        _showSearchHistory = _searchFocusNode.hasFocus &&
            (SearchHistoryService.searchHistory.value.isNotEmpty ||
                _searchQuery.isNotEmpty);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      Get.to(() => const LeaderBoard())?.then((_) {
        if (mounted) setState(() => _selectedIndex = 2);
      });
    } else if (index == 1) {
      Get.to(() => const AchievementPage())?.then((_) {
        if (mounted) setState(() => _selectedIndex = 2);
      });
    } else if (index == 2) {
      // Beranda - do nothing
    } else if (index == 3) {
      Get.to(() => const SettingsPage())?.then((_) {
        if (mounted) setState(() => _selectedIndex = 2);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: ColoredBox(
          color: bgColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 12),
              Expanded(
                child: ValueListenableBuilder<List<HomepageQuizPackage>>(
                  valueListenable: HomepageQuizService.packages,
                  builder: (context, packageList, _) {
                    if (packageList.isEmpty) {
                      return ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          _buildSectionTitle(),
                          const SizedBox(height: 12),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 32),
                                const CircularProgressIndicator(),
                                const SizedBox(height: 16),
                                Text(
                                  'Memuat paket...',
                                  style: TextStyle(
                                      color: Colors.grey[500], fontSize: 13),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () =>
                                      HomepageQuizService.loadPackages(),
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildSectionTitle(),
                        const SizedBox(height: 12),
                        ..._buildPackageCards(packageList),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final subColor = theme.textTheme.bodySmall?.color;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Get.to(() => const ProfilePage())?.then((_) {
                if (mounted) setState(() => _selectedIndex = 2);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.cardColor,
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ValueListenableBuilder<String>(
                valueListenable: AvatarService.currentAvatarUrl,
                builder: (context, avatarUrl, _) {
                  return ProfileAvatar(
                    radius: 24,
                    imageUrl: avatarUrl,
                    fallbackColor: theme.cardColor,
                    name: ProfileService.userName.value,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 14),
          ValueListenableBuilder<String>(
            valueListenable: ProfileService.userName,
            builder: (context, name, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                ValueListenableBuilder<List<QuizProgress>>(
                  valueListenable: QuizProgressService.progress,
                  builder: (context, progresses, _) {
                    final level = progresses.isEmpty
                        ? 1
                        : progresses
                            .map((p) => p.level)
                            .reduce((a, b) => a > b ? a : b);
                    return Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 12, color: subColor),
                        const SizedBox(width: 4),
                        Text(
                          "Level $level",
                          style: TextStyle(color: subColor, fontSize: 12),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim().toLowerCase();
                _showSearchHistory = _searchFocusNode.hasFocus &&
                    (SearchHistoryService.searchHistory.value.isNotEmpty ||
                        _searchQuery.isNotEmpty);
              });
            },
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                SearchHistoryService.addToHistory(value.trim());
              }
              setState(() {
                _showSearchHistory = false;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari paket quiz...',
              prefixIcon: Icon(Icons.search_rounded,
                  color: theme.textTheme.bodySmall?.color, size: 22),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear_rounded,
                          size: 20, color: theme.textTheme.bodySmall?.color),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _showSearchHistory = _searchFocusNode.hasFocus &&
                              SearchHistoryService
                                  .searchHistory.value.isNotEmpty;
                        });
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              isDense: true,
            ),
          ),
        ),
        if (_showSearchHistory)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.history,
                          size: 16, color: theme.textTheme.bodySmall?.color),
                      const SizedBox(width: 8),
                      Text(
                        'Pencarian Terakhir',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () async {
                          await SearchHistoryService.clearHistory();
                          setState(() {
                            _showSearchHistory = false;
                          });
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(40, 30),
                        ),
                        child: const Text(
                          'Hapus',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ...SearchHistoryService.searchHistory.value
                    .take(5)
                    .map((query) => ListTile(
                          dense: true,
                          leading: Icon(Icons.search,
                              size: 16,
                              color: theme.textTheme.bodySmall?.color),
                          title: Text(
                            query,
                            style: TextStyle(
                                fontSize: 14,
                                color: theme.textTheme.bodyLarge?.color),
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.close,
                                size: 16,
                                color: theme.textTheme.bodySmall?.color),
                            onPressed: () async {
                              await SearchHistoryService.removeFromHistory(
                                  query);
                              setState(() {});
                            },
                          ),
                          onTap: () {
                            _searchController.text = query;
                            setState(() {
                              _searchQuery = query.toLowerCase();
                              _showSearchHistory = false;
                            });
                            SearchHistoryService.addToHistory(query);
                          },
                        ))
                    .toList(),
              ],
            ),
          ),
      ],
    );
  }

  // ============ BUILD PACKAGE CARDS (BUKAN QUIZ CARD) ============
  List<Widget> _buildPackageCards(List<HomepageQuizPackage> packages) {
    final filtered = _searchQuery.isEmpty
        ? packages
        : packages.where((item) {
            return item.title.toLowerCase().contains(_searchQuery) ||
                item.description.toLowerCase().contains(_searchQuery);
          }).toList();

    if (filtered.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              'Tidak ada paket quiz yang cocok',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
            ),
          ),
        ),
      ];
    }

    final List<Widget> cards = [];
    for (int i = 0; i < filtered.length; i++) {
      cards.add(_buildPackageCard(filtered[i]));
      if (i < filtered.length - 1) {
        cards.add(const SizedBox(height: 16));
      }
    }
    return cards;
  }

  Widget _buildPackageCard(HomepageQuizPackage package) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final subColor = theme.textTheme.bodySmall?.color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Navigasi ke halaman detail package (list quiz di dalam package)
          Get.to(() => PackageDetailPage(package: package));
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(
                    theme.brightness == Brightness.dark ? 0.25 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  package.imagePath,
                  width: 68,
                  height: 68,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 68,
                    height: 68,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.image_not_supported_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.quiz, size: 12, color: subColor),
                        const SizedBox(width: 4),
                        Text(
                          '${package.quizCount} Quiz',
                          style: TextStyle(fontSize: 11, color: subColor),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.layers, size: 12, color: subColor),
                        const SizedBox(width: 4),
                        Text(
                          '${package.totalLevels} Level',
                          style: TextStyle(fontSize: 11, color: subColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      package.description,
                      style: TextStyle(
                          fontSize: 12, height: 1.35, color: subColor),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: theme.colorScheme.primary.withOpacity(0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle() {
    final theme = Theme.of(context);
    final labelColor = theme.textTheme.bodySmall?.color ??
        theme.textTheme.bodyLarge?.color?.withOpacity(0.7);
    final dividerColor = theme.dividerColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(
                  theme.brightness == Brightness.dark ? 0.3 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Skor",
                        style: TextStyle(
                            fontSize: 13,
                            color: labelColor,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<int>(
                      valueListenable: ScoreService.score,
                      builder: (context, value, _) {
                        final valueColor = theme.textTheme.bodyLarge?.color;
                        return Text(
                          "$value",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: valueColor,
                          ),
                        );
                      },
                    ),
                  ]),
            ),
            Container(width: 1, height: 44, color: dividerColor),
            Expanded(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Peringkat",
                        style: TextStyle(
                            fontSize: 13,
                            color: labelColor,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<int>(
                      valueListenable: ScoreService.score,
                      builder: (context, _, __) {
                        final valueColor = theme.textTheme.bodyLarge?.color;
                        final rank = ScoreService.currentUserRank;
                        return Text(
                          "$rank",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: valueColor,
                          ),
                        );
                      },
                    ),
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Beranda',
                index: 2,
                isSelected: _selectedIndex == 2,
              ),
              const SizedBox(width: 12),
              _buildNavItem(
                icon: Icons.emoji_events_rounded,
                label: 'Peringkat',
                index: 0,
                isSelected: _selectedIndex == 0,
              ),
              const SizedBox(width: 12),
              _buildNavItem(
                icon: Icons.star_rounded,
                label: 'Pencapaian',
                index: 1,
                isSelected: _selectedIndex == 1,
              ),
              const SizedBox(width: 12),
              _buildNavItem(
                icon: Icons.settings_rounded,
                label: 'Pengaturan',
                index: 3,
                isSelected: _selectedIndex == 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.textTheme.bodySmall?.color;

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(30),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
