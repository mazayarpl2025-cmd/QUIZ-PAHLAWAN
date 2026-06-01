import 'package:flutter/material.dart';
import 'services/achievement_model.dart';
import 'services/achievement_service.dart';

class AchievementPage extends StatelessWidget {
  const AchievementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final subColor = theme.textTheme.bodySmall?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.cardColor,
        elevation: 0,
        title: Text(
          'Pencapaian',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          AchievementService.achievements,
          AchievementService.totalXP,
          AchievementService.playerLevel,
        ]),
        builder: (context, _) {
          final all = AchievementService.achievements.value;
          final unlocked = all.where((a) => a.isUnlocked).toList()
            ..sort((a, b) => (b.unlockedAt ?? DateTime(0))
                .compareTo(a.unlockedAt ?? DateTime(0)));
          final locked = all.where((a) => !a.isUnlocked).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              _SummaryBanner(theme: theme),
              const SizedBox(height: 16),
              _FilterChips(theme: theme, subColor: subColor),
              const SizedBox(height: 20),
              if (unlocked.isNotEmpty) ...[
                _SectionHeader(
                  label: 'Telah dicapai',
                  icon: Icons.emoji_events_rounded,
                  color: Colors.amber,
                  theme: theme,
                ),
                const SizedBox(height: 12),
                ...unlocked.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AchievementCard(
                          achievement: a, isUnlocked: true, theme: theme),
                    )),
                const SizedBox(height: 20),
              ],
              if (locked.isNotEmpty) ...[
                _SectionHeader(
                  label: 'Belum dicapai',
                  icon: Icons.lock_rounded,
                  color: subColor ?? Colors.grey,
                  theme: theme,
                ),
                const SizedBox(height: 12),
                ...locked.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AchievementCard(
                          achievement: a, isUnlocked: false, theme: theme),
                    )),
              ],
              if (unlocked.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.lock_rounded,
                            size: 48, color: subColor?.withOpacity(0.35)),
                        const SizedBox(height: 12),
                        Text(
                          'Selesaikan quiz untuk membuka pencapaian!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: subColor, fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ── Summary banner ──────────────────────────────────────────────────────────

class _SummaryBanner extends StatelessWidget {
  final ThemeData theme;
  const _SummaryBanner({required this.theme});

  @override
  Widget build(BuildContext context) {
    final all = AchievementService.achievements.value;
    final unlockedCount = all.where((a) => a.isUnlocked).length;
    final level = AchievementService.playerLevel.value;
    final xpCurrent = AchievementService.xpInCurrentLevel();
    final xpNeeded = AchievementService.xpRequiredForCurrentLevel();
    final progress = AchievementService.levelProgress();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withOpacity(0.85),
            theme.colorScheme.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: achievements count + level badge
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded,
                  color: Colors.amber, size: 26),
              const SizedBox(width: 8),
              Text(
                '$unlockedCount / ${all.length} Pencapaian',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Level $level',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // XP progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$xpCurrent / $xpNeeded XP  •  menuju Level ${level + 1}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ── Filter chips ─────────────────────────────────────────────────────────────

class _FilterChips extends StatefulWidget {
  final ThemeData theme;
  final Color? subColor;
  const _FilterChips({required this.theme, this.subColor});

  @override
  State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  // null means "all"
  AchievementType? _selected;

  static const _labels = {
    null: 'Semua',
    AchievementType.levelClear: 'Level Clear',
    AchievementType.packageMaster: 'Paket',
    AchievementType.levelUp: 'Level Up',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _labels.entries.map((e) {
          final isActive = _selected == e.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selected = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isActive
                      ? widget.theme.colorScheme.primary
                      : widget.theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? widget.theme.colorScheme.primary
                        : widget.theme.dividerColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? Colors.white
                        : widget.subColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final ThemeData theme;

  const _SectionHeader({
    required this.label,
    required this.icon,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}

// ── Achievement card ──────────────────────────────────────────────────────────

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final ThemeData theme;

  const _AchievementCard({
    required this.achievement,
    required this.isUnlocked,
    required this.theme,
  });

  // Color + icon per type
  static const _typeIcon = {
    AchievementType.levelClear: Icons.military_tech_rounded,
    AchievementType.packageMaster: Icons.inventory_2_rounded,
    AchievementType.levelUp: Icons.trending_up_rounded,
  };

  Color _typeColor(BuildContext context) {
    switch (achievement.type) {
      case AchievementType.levelClear:
        return const Color(0xFF534AB7); // purple
      case AchievementType.packageMaster:
        return const Color(0xFF0F6E56); // teal
      case AchievementType.levelUp:
        return const Color(0xFF854F0B); // amber
    }
  }

  Color _typeBg(BuildContext context) {
    switch (achievement.type) {
      case AchievementType.levelClear:
        return const Color(0xFFEEEDFE);
      case AchievementType.packageMaster:
        return const Color(0xFFE1F5EE);
      case AchievementType.levelUp:
        return const Color(0xFFFAEEDA);
    }
  }

  String get _typeLabel {
    switch (achievement.type) {
      case AchievementType.levelClear:
        return 'Level Clear';
      case AchievementType.packageMaster:
        return 'Paket';
      case AchievementType.levelUp:
        return 'Level Up';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = theme.textTheme.bodyLarge?.color;
    final subColor = theme.textTheme.bodySmall?.color;
    final typeColor = isUnlocked
        ? _typeColor(context)
        : (subColor ?? Colors.grey);
    final typeBg = isUnlocked
        ? _typeBg(context)
        : theme.colorScheme.surfaceContainerHighest;

    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.55,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: isUnlocked
              ? Border.all(
                  color: _typeColor(context).withOpacity(0.35), width: 1.5)
              : null,
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(
                  theme.brightness == Brightness.dark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon circle
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: typeBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUnlocked
                    ? _typeIcon[achievement.type]!
                    : Icons.lock_rounded,
                color: typeColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Title + type badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    achievement.description,
                    style: TextStyle(fontSize: 12, color: subColor),
                  ),
                  const SizedBox(height: 6),
                  // Type badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: typeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _typeLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: typeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // XP reward
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '+${achievement.xpReward}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isUnlocked ? typeColor : subColor,
                  ),
                ),
                Text(
                  'XP',
                  style: TextStyle(fontSize: 10, color: subColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
