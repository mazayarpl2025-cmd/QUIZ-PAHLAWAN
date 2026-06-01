enum AchievementType { levelClear, packageMaster, levelUp }

class Achievement {
  final String id;
  final String title;
  final String description;
  final AchievementType type;
  final int xpReward;

  // Unlock conditions (only the relevant one is non-null)
  final int? requiredTotalLevels;   // for levelClear type
  final String? requiredPackageId;  // for packageMaster type
  final int? requiredPlayerLevel;   // for levelUp type

  bool isUnlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.xpReward,
    this.requiredTotalLevels,
    this.requiredPackageId,
    this.requiredPlayerLevel,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Achievement copyWith({bool? isUnlocked, DateTime? unlockedAt}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      type: type,
      xpReward: xpReward,
      requiredTotalLevels: requiredTotalLevels,
      requiredPackageId: requiredPackageId,
      requiredPlayerLevel: requiredPlayerLevel,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}
