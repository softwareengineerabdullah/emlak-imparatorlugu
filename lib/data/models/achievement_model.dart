class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final String category;
  final String reward;
  bool isUnlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.reward,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'isUnlocked': isUnlocked,
    'unlockedAt': unlockedAt?.millisecondsSinceEpoch,
  };

  Achievement copyFrom(Map<String, dynamic> j) {
    isUnlocked = j['isUnlocked'] ?? false;
    final ms = j['unlockedAt'];
    unlockedAt = ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    return this;
  }
}

// ── Günlük Görev ──────────────────────────────────────────────────────────

enum MissionDifficulty { kolay, orta, zor }
enum MissionType {
  levelUp, tapCount, earncash, upgradeCount, eventDecide,
  watchAd, openCity, survive, reachPerSec
}

class DailyMission {
  final String          id;
  final String          title;
  final String          reward;
  final MissionDifficulty difficulty;
  final MissionType     type;
  final double          target;
  double                progress;
  bool                  isComplete;

  DailyMission({
    required this.id,
    required this.title,
    required this.reward,
    required this.difficulty,
    required this.type,
    required this.target,
    this.progress = 0,
    this.isComplete = false,
  });

  double get pct => (progress / target).clamp(0, 1);

  Map<String, dynamic> toJson() => {
    'id': id,
    'progress': progress,
    'isComplete': isComplete,
  };
}
