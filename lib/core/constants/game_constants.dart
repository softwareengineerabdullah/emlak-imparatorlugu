/// Oyunun tüm sayısal sabitleri
class GameConstants {
  GameConstants._();

  // ── Başlangıç ────────────────────────────────────────────────────────
  static const double startingCash   = 10000;
  static const double baseMaintenancePct = 0.10; // gelirin %10'u gider

  // ── Fiyat Büyümesi ────────────────────────────────────────────────────
  static const double levelCostMultiplier   = 1.15;  // her levelde fiyat x1.15
  static const double managerCostMultiplier = 50;    // mülk maliyeti × 50

  // ── Milestone level bonusları ─────────────────────────────────────────
  static const Map<int, double> levelBonuses = {
    10:   2.0,
    25:   3.0,
    50:   5.0,
    100:  10.0,
    200:  25.0,
    500:  50.0,
    1000: 100.0,
  };

  // ── Tick süresi ───────────────────────────────────────────────────────
  static const int tickMs = 100;          // 100ms tick
  static const double tickPerSecond = 10; // 1000/100

  // ── Boost ─────────────────────────────────────────────────────────────
  static const int boostDurationSec   = 3600;  // 1 saat
  static const double boostMultiplier = 2.0;
  static const double instantMultiplier = 10.0;
  static const int   instantDurationSec  = 30;

  // ── Offline ───────────────────────────────────────────────────────────
  static const int maxOfflineHours = 8;
  static const int maxOfflineHoursWithAd = 24;

  // ── İflas ─────────────────────────────────────────────────────────────
  static const double bankruptcyThreshold = -50000;  // -50K ₺ altı kırmızı
  static const double bankruptcyForced    = -200000; // -200K ₺ = iflas

  // ── Prestij ───────────────────────────────────────────────────────────
  static const double prestigeMultiplierBase = 2.0;
  static const double prestigeMultiplierStep = 0.5; // her prestijde +0.5

  // ── Satış Değeri ──────────────────────────────────────────────────────
  static const double sellPct         = 0.60; // değerinin %60'ı
  static const double bankruptcySellPct = 0.45; // iflasta %45

  // ── Kredi ─────────────────────────────────────────────────────────────
  static const double loanInterestRate = 0.30; // %30 faiz / ay

  // ── Kiracı ────────────────────────────────────────────────────────────
  static const int tenantSatisfactionMax = 100;
  static const int tenantLeaveThreshold  = 30;

  // ── Para formatı eşikleri ─────────────────────────────────────────────
  static const double kBin      = 1e3;
  static const double kMilyon   = 1e6;
  static const double kMilyar   = 1e9;
  static const double kTrilyon  = 1e12;
  static const double kKatrilyon = 1e15;
  static const double kKentilyon = 1e18;

  // ── AdMob test ID'leri (production'da değiştir) ───────────────────────
  static const String androidBannerId     = 'ca-app-pub-3940256099942544/6300978111';
  static const String androidInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String androidRewardedId   = 'ca-app-pub-3940256099942544/5224354917';
  static const String iosBannerId         = 'ca-app-pub-3940256099942544/2934735716';
  static const String iosInterstitialId   = 'ca-app-pub-3940256099942544/4411468910';
  static const String iosRewardedId       = 'ca-app-pub-3940256099942544/1712485313';
}
