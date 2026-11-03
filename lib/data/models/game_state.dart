import 'property_model.dart';

/// Tüm oyun state'i — JSON serializable
class GameState {
  // ── Para ────────────────────────────────────────────────────────────────
  double cash;
  double totalEarned;
  double totalSpent;
  double loan;              // kredi borcu
  double loanInterestAcc;   // birikmiş faiz

  // ── Aktif şehir ve mülkler ──────────────────────────────────────────────
  int    currentCityIndex;
  Map<int, List<PropertyState>> cityProperties; // şehir index → mülk listesi

  // ── Prestij ─────────────────────────────────────────────────────────────
  int    prestigeCount;
  double prestigeMultiplier;

  // ── Boost ───────────────────────────────────────────────────────────────
  int    boostSecondsLeft;
  bool   instantBoostActive;
  int    instantBoostSecondsLeft;

  // ── Unlock ──────────────────────────────────────────────────────────────
  Set<int>    unlockedCities;
  Set<int>    unlockedPropertyTypes;  // hangi mülk tipleri bu şehirde aktif

  // ── Başarım & Görev ─────────────────────────────────────────────────────
  Set<String> unlockedAchievements;
  List<String> activeMissionIds;
  Map<String, double> missionProgress;
  DateTime?   lastMissionReset;
  int         dailyStreak;
  DateTime?   lastLoginDate;

  // ── İstatistik ──────────────────────────────────────────────────────────
  int    totalTaps;
  int    totalEvents;
  int    totalBankruptcies;
  int    newsReadCount;

  // ── Zaman ───────────────────────────────────────────────────────────────
  DateTime?   lastSaveTime;

  GameState({
    this.cash = 10000,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.loan = 0,
    this.loanInterestAcc = 0,
    this.currentCityIndex = 0,
    Map<int, List<PropertyState>>? cityProperties,
    this.prestigeCount = 0,
    this.prestigeMultiplier = 1.0,
    this.boostSecondsLeft = 0,
    this.instantBoostActive = false,
    this.instantBoostSecondsLeft = 0,
    Set<int>? unlockedCities,
    Set<int>? unlockedPropertyTypes,
    Set<String>? unlockedAchievements,
    List<String>? activeMissionIds,
    Map<String, double>? missionProgress,
    this.lastMissionReset,
    this.dailyStreak = 0,
    this.lastLoginDate,
    this.totalTaps = 0,
    this.totalEvents = 0,
    this.totalBankruptcies = 0,
    this.newsReadCount = 0,
    this.lastSaveTime,
  })  : cityProperties = cityProperties ?? {},
        unlockedCities = unlockedCities ?? {0},
        unlockedPropertyTypes = unlockedPropertyTypes ?? {0},
        unlockedAchievements = unlockedAchievements ?? {},
        activeMissionIds = activeMissionIds ?? [],
        missionProgress = missionProgress ?? {};

  // ── Hesaplanan değerler ──────────────────────────────────────────────────
  bool get isBoosted         => boostSecondsLeft > 0;
  bool get isInstantBoosted  => instantBoostActive && instantBoostSecondsLeft > 0;
  double get activeMultiplier =>
      prestigeMultiplier *
      (isBoosted ? 2.0 : 1.0) *
      (isInstantBoosted ? 10.0 : 1.0);

  bool get isBankrupt => cash < -200000;
  bool get isCritical => cash < -50000;

  // ── Serialization ────────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'cash': cash,
    'totalEarned': totalEarned,
    'totalSpent': totalSpent,
    'loan': loan,
    'loanInterestAcc': loanInterestAcc,
    'currentCityIndex': currentCityIndex,
    'cityProperties': cityProperties.map(
      (k, v) => MapEntry(k.toString(), v.map((p) => p.toJson()).toList()),
    ),
    'prestigeCount': prestigeCount,
    'prestigeMultiplier': prestigeMultiplier,
    'boostSecondsLeft': boostSecondsLeft,
    'unlockedCities': unlockedCities.toList(),
    'unlockedPropertyTypes': unlockedPropertyTypes.toList(),
    'unlockedAchievements': unlockedAchievements.toList(),
    'activeMissionIds': activeMissionIds,
    'missionProgress': missionProgress,
    'lastMissionReset': lastMissionReset?.millisecondsSinceEpoch,
    'dailyStreak': dailyStreak,
    'lastLoginDate': lastLoginDate?.millisecondsSinceEpoch,
    'totalTaps': totalTaps,
    'totalEvents': totalEvents,
    'totalBankruptcies': totalBankruptcies,
    'newsReadCount': newsReadCount,
    'lastSaveTime': DateTime.now().millisecondsSinceEpoch,
  };

  factory GameState.fromJson(Map<String, dynamic> j) {
    final rawProps = j['cityProperties'] as Map<String, dynamic>? ?? {};
    final cityProps = rawProps.map((k, v) => MapEntry(
      int.parse(k),
      (v as List).map((p) => PropertyState.fromJson(p as Map<String, dynamic>)).toList(),
    ));

    return GameState(
      cash: (j['cash'] as num?)?.toDouble() ?? 10000,
      totalEarned: (j['totalEarned'] as num?)?.toDouble() ?? 0,
      totalSpent: (j['totalSpent'] as num?)?.toDouble() ?? 0,
      loan: (j['loan'] as num?)?.toDouble() ?? 0,
      loanInterestAcc: (j['loanInterestAcc'] as num?)?.toDouble() ?? 0,
      currentCityIndex: j['currentCityIndex'] ?? 0,
      cityProperties: cityProps,
      prestigeCount: j['prestigeCount'] ?? 0,
      prestigeMultiplier: (j['prestigeMultiplier'] as num?)?.toDouble() ?? 1.0,
      boostSecondsLeft: j['boostSecondsLeft'] ?? 0,
      unlockedCities: Set<int>.from(j['unlockedCities'] ?? [0]),
      unlockedPropertyTypes: Set<int>.from(j['unlockedPropertyTypes'] ?? [0]),
      unlockedAchievements: Set<String>.from(j['unlockedAchievements'] ?? []),
      activeMissionIds: List<String>.from(j['activeMissionIds'] ?? []),
      missionProgress: Map<String, double>.from(
        (j['missionProgress'] as Map?)?.map((k, v) => MapEntry(k.toString(), (v as num).toDouble())) ?? {},
      ),
      lastMissionReset: j['lastMissionReset'] != null
          ? DateTime.fromMillisecondsSinceEpoch(j['lastMissionReset'])
          : null,
      dailyStreak: j['dailyStreak'] ?? 0,
      lastLoginDate: j['lastLoginDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(j['lastLoginDate'])
          : null,
      totalTaps: j['totalTaps'] ?? 0,
      totalEvents: j['totalEvents'] ?? 0,
      totalBankruptcies: j['totalBankruptcies'] ?? 0,
      newsReadCount: j['newsReadCount'] ?? 0,
      lastSaveTime: j['lastSaveTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(j['lastSaveTime'])
          : null,
    );
  }
}
