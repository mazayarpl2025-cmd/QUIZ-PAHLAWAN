import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/score_service.dart';
import 'package:flutter_application_1/profile_avatar_service.dart';
// Add this import

class LeaderBoard extends StatefulWidget {
  const LeaderBoard({super.key});

  @override
  State<LeaderBoard> createState() => _LeaderBoardState();
}

class _LeaderBoardState extends State<LeaderBoard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScoreService.loadAllUsers();
    });
  }

  static const List<Color> avatarColors = [
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFFFF9800),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF00BCD4),
    Color(0xFF8BC34A),
    Color(0xFFFF5722),
  ];

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _header(context),
            const SizedBox(height: 24),
            SizedBox(height: 260, child: _topThree(context)),
            const SizedBox(height: 12),
            _leaderboardList(context),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final fg =
        theme.appBarTheme.foregroundColor ?? theme.textTheme.bodyLarge?.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: fg, size: 20),
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Center(
              child: Text(
                "Peringkat",
                style: theme.appBarTheme.titleTextStyle ??
                    TextStyle(
                        color: fg,
                        fontSize: 18,
                        fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // Avatar widget — uses avatarUrl from Firestore if available, else initials
  Widget _avatar({
    required double size,
    required Color color,
    ThemeData? theme,
    String? name,
    String? avatarUrl,
  }) {
    final surfaceColor = theme?.cardColor ?? Colors.white;
    final shadowColor = theme?.shadowColor ?? Colors.black;

    return Container(
      width: size + 8,
      height: size + 8,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: surfaceColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: shadowColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: ProfileAvatar(
        radius: size / 2,
        imageUrl: avatarUrl ?? '',
        fallbackColor: color,
        name: name,
      ),
    );
  }

  Widget _topThree(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color;
    final subColor = theme.textTheme.bodySmall?.color;

    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: ScoreService.leaderboardUsers,
      builder: (context, players, _) {
        if (players.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 40),
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading leaderboard...'),
              ],
            ),
          );
        }

        final top = players.take(3).toList();
        final first = top.isNotEmpty ? top[0] : {"name": "-", "score": 0, "avatarUrl": "", "level": 1};
        final second = top.length > 1 ? top[1] : {"name": "-", "score": 0, "avatarUrl": "", "level": 1};
        final third = top.length > 2 ? top[2] : {"name": "-", "score": 0, "avatarUrl": "", "level": 1};

        return LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            const centerSize = 74.0;
            const sideSize = 56.0;
            final centerLeft = (w - centerSize) / 2;
            final sideOffset = w * 0.18;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 85,
                  left: 20,
                  right: 20,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.only(
                        top: 70, left: 12, right: 12, bottom: 16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(30)),
                      boxShadow: [
                        BoxShadow(
                          color: theme.shadowColor.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _topUser(context, "${second['score']}", second['name'] as String,
                            textColor: textColor, subColor: subColor),
                        _topUser(context, "${first['score']}", first['name'] as String,
                            highlight: true, textColor: textColor, subColor: subColor),
                        _topUser(context, "${third['score']}", third['name'] as String,
                            textColor: textColor, subColor: subColor),
                      ],
                    ),
                  ),
                ),
                Positioned(
                    top: 65,
                    left: centerLeft,
                    child: _avatar(
                        size: centerSize,
                        color: avatarColors[0],
                        theme: theme,
                        name: first['name'] as String,
                        avatarUrl: first['avatarUrl'] as String?)),
                Positioned(
                    top: 95,
                    left: 120 - sideOffset,
                    child: _avatar(
                        size: sideSize,
                        color: avatarColors[1],
                        theme: theme,
                        name: second['name'] as String,
                        avatarUrl: second['avatarUrl'] as String?)),
                Positioned(
                    top: 95,
                    right: 120 - sideOffset,
                    child: _avatar(
                        size: sideSize,
                        color: avatarColors[2],
                        theme: theme,
                        name: third['name'] as String,
                        avatarUrl: third['avatarUrl'] as String?)),
              ],
            );
          },
        );
      },
    );
  }

  Widget _topUser(BuildContext ctx, String score, String name,
      {bool highlight = false, Color? textColor, Color? subColor}) {
    final theme = Theme.of(ctx);
    final fg = textColor ?? theme.textTheme.bodyLarge?.color;
    final sub = subColor ?? theme.textTheme.bodySmall?.color;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(score,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: highlight ? 17 : 15,
                  color: fg)),
          const SizedBox(height: 6),
          Text(name,
              style: TextStyle(fontSize: 12, color: sub),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _leaderboardList(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(top: 25),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ValueListenableBuilder<List<Map<String, dynamic>>>(
          valueListenable: ScoreService.leaderboardUsers,
          builder: (context, players, _) {
            if (players.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading leaderboard...'),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: players.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 28, color: theme.dividerColor),
              itemBuilder: (context, index) {
                final p = players[index];
                final avatarIndex = index % avatarColors.length;
                final rank = index + 1;

                Widget rankIndicator;
                if (rank == 1) {
                  rankIndicator = Icon(Icons.emoji_events,
                      color: Colors.amber.shade700, size: 24);
                } else if (rank == 2) {
                  rankIndicator = Icon(Icons.emoji_events,
                      color: Colors.grey.shade400, size: 24);
                } else if (rank == 3) {
                  rankIndicator = Icon(Icons.emoji_events,
                      color: Colors.orange.shade800, size: 24);
                } else {
                  rankIndicator = Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      "$rank",
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  );
                }

                return Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: rankIndicator,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Uses avatarUrl stored in Firestore per user
                    ProfileAvatar(
                      radius: 24,
                      imageUrl: p['avatarUrl'] as String? ?? '',
                      fallbackColor: avatarColors[avatarIndex],
                      name: p['name'] as String,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p["name"] as String,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          // FIXED: Show quiz level and achievements properly
                          Text(
                            "Quiz Level ${p["level"]} • ${p["achievements"]} Piala",
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "${p["score"]}",
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Icon(Icons.arrow_drop_up_rounded,
                            color: Colors.green.shade600, size: 20),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}