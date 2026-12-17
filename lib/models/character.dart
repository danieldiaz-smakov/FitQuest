class Character {
  final int totalXp;
  final int rankStartXp;
  final int level;
  final String rankName;
  final int? xpToNextRank;

  const Character({
    required this.totalXp,
    required this.rankStartXp,
    required this.level,
    required this.rankName,
    required this.xpToNextRank,
  });

  factory Character.fromJson(Map<String, dynamic> json) => Character(
        totalXp: json['totalXp'] as int,
        rankStartXp: json['rankStartXp'] as int,
        level: json['level'] as int,
        rankName: json['rankName'] as String,
        xpToNextRank: json['xpToNextRank'] as int?,
      );

  double get xpProgress {
    if (xpToNextRank == null) return 1.0;
    final inRank = totalXp - rankStartXp;
    final needed = xpToNextRank! + inRank;
    return needed == 0 ? 0 : inRank / needed;
  }
}
