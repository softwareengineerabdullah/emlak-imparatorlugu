import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../core/constants/game_constants.dart';
import '../../core/services/save_service.dart';
import '../models/game_state.dart';
import '../models/property_model.dart';
import '../models/event_model.dart';
import '../content/properties_data.dart';
import '../content/events_data.dart';
import '../content/cities_data.dart';

class GameRepository extends ChangeNotifier {
  GameState _state = GameState();
  final SaveService _saveService = SaveService();
  final Random _rng = Random();

  Timer? _tickTimer;
  Timer? _saveTimer;
  Timer? _eventTimer;
  Timer? _eventCountdownTimer;
  int _ticksSinceLastEvent = 0;
  static const int _eventIntervalTicks = 1800; // ~3dk @100ms tick

  // UI throttle — hesaplama her tick, rebuild her 3 tick (300ms)
  int _uiThrottleCount = 0;
  static const int _uiThrottle = 3;
  bool _bankruptcyFired = false;

  // Aktif event
  GameEvent? _activeEvent;
  int _eventCountdownSec = 0;

  // Floating money callbacks
  void Function(double amount, int propIndex)? onMoneyFloating;
  void Function(String achievementTitle)? onAchievementUnlocked;
  void Function(double cash)? onBankruptcyTriggered;

  // ── Getters ──────────────────────────────────────────────────────────────
  GameState get state => _state;
  GameEvent? get activeEvent => _activeEvent;
  int get eventCountdown => _eventCountdownSec;
  List<PropertyType> get propertyTypes => kPropertyTypes;
  List<CityConfig> get cities => kCities;

  List<PropertyState> get currentProperties =>
      _state.cityProperties[_state.currentCityIndex] ?? [];

  double get totalIncomePerSec {
    double total = 0;
    for (final props in _state.cityProperties.values) {
      for (final p in props) {
        if (!p.isEmpty) {
          final type = kPropertyTypes[p.typeIndex];
          final tenant = p.tenantType != null
              ? kTenantConfigs.firstWhere((t) => t.type == p.tenantType)
              : null;
          final tenantMult = tenant?.rentMultiplier ?? 1.0;
          total += type.incomeAtLevel(p.level) * tenantMult * _state.activeMultiplier;
        }
      }
    }
    return total;
  }

  double get totalMaintenancePerSec => totalIncomePerSec * GameConstants.baseMaintenancePct;

  double get netIncomePerSec => totalIncomePerSec - totalMaintenancePerSec;

  // ── Başlatma ─────────────────────────────────────────────────────────────
  Future<void> init() async {
    _state = await _saveService.load();
    _handleOfflineEarnings();
    _handleDailyStreak();
    _startTick();
    _startAutoSave();
    _scheduleNextEvent();
    notifyListeners();
  }

  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(
      const Duration(milliseconds: GameConstants.tickMs),
      (_) => _onTick(),
    );
  }

  void _startAutoSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _saveService.save(_state);
    });
  }

  // ── Tick ─────────────────────────────────────────────────────────────────
  void _onTick() {
    final double dt = GameConstants.tickMs / 1000.0;

    // Boost süreleri
    if (_state.boostSecondsLeft > 0) {
      _state.boostSecondsLeft -= dt.toInt();
      if (_state.boostSecondsLeft < 0) _state.boostSecondsLeft = 0;
    }
    if (_state.instantBoostSecondsLeft > 0) {
      _state.instantBoostSecondsLeft--;
      if (_state.instantBoostSecondsLeft <= 0) _state.instantBoostActive = false;
    }

    // Gelir hesapla
    double income = 0;
    for (final entry in _state.cityProperties.entries) {
      final props = entry.value;
      for (final p in props) {
        if (!p.isEmpty && p.hasManager) {
          final type = kPropertyTypes[p.typeIndex];
          final tenant = p.tenantType != null
              ? kTenantConfigs.firstWhere((t) => t.type == p.tenantType)
              : null;
          final tenantMult = tenant?.rentMultiplier ?? 1.0;
          final earn = type.incomeAtLevel(p.level) * tenantMult * _state.activeMultiplier * dt;
          income += earn;
        }
      }
    }

    // Bakım giderleri
    final maintenance = income * GameConstants.baseMaintenancePct;

    // Kredi faizi
    double interest = 0;
    if (_state.loan > 0) {
      interest = _state.loan * (GameConstants.loanInterestRate / 30 / 86400) * GameConstants.tickMs;
    }

    final net = income - maintenance - interest;
    _state.cash += net;
    _state.loanInterestAcc += interest;
    if (net > 0) {
      _state.totalEarned += net;
    }

    // İflas kontrolü — sadece 1 kez tetikle
    if (_state.isBankrupt && !_bankruptcyFired && onBankruptcyTriggered != null) {
      _bankruptcyFired = true;
      onBankruptcyTriggered!(_state.cash);
    } else if (!_state.isBankrupt) {
      _bankruptcyFired = false;
    }

    // Event zamanlaması
    _ticksSinceLastEvent++;
    if (_ticksSinceLastEvent >= _eventIntervalTicks && _activeEvent == null) {
      _triggerRandomEvent();
      _ticksSinceLastEvent = 0;
    }

    // UI rebuild throttle — her 3 tick'te 1 rebuild
    _uiThrottleCount++;
    if (_uiThrottleCount >= _uiThrottle) {
      _uiThrottleCount = 0;
      notifyListeners();
    }
  }

  // ── Tap ──────────────────────────────────────────────────────────────────
  void tapProperty(int cityIndex, int propertyStateIndex) {
    final props = _state.cityProperties[cityIndex];
    if (props == null || propertyStateIndex >= props.length) return;
    final p = props[propertyStateIndex];
    final type = kPropertyTypes[p.typeIndex];
    final tenant = p.tenantType != null
        ? kTenantConfigs.firstWhere((t) => t.type == p.tenantType)
        : null;
    final tenantMult = tenant?.rentMultiplier ?? 1.0;
    final earn = type.incomeAtLevel(p.level) * tenantMult * _state.activeMultiplier * 0.5;
    _state.cash += earn;
    _state.totalEarned += earn;
    _state.totalTaps++;
    onMoneyFloating?.call(earn, p.typeIndex);
    _checkAchievements();
    notifyListeners();
  }

  // ── Satın Al ─────────────────────────────────────────────────────────────
  bool buyProperty(int typeIndex) {
    final type = kPropertyTypes[typeIndex];
    final cost = type.basePrice;
    if (_state.cash < cost) return false;

    _state.cash -= cost;
    _state.totalSpent += cost;

    final props = _state.cityProperties.putIfAbsent(_state.currentCityIndex, () => []);
    // Aynı tip zaten varsa level'i artır gibi yapabiliriz — yoksa yeni ekle
    final existing = props.where((p) => p.typeIndex == typeIndex).firstOrNull;
    if (existing != null) {
      _levelUp(existing, type);
    } else {
      props.add(PropertyState(
        id: '${_state.currentCityIndex}_$typeIndex',
        typeIndex: typeIndex,
        tenantType: _randomTenant(),
      ));
      _state.unlockedPropertyTypes.add(typeIndex);
    }

    _checkAchievements();
    notifyListeners();
    return true;
  }

  void _levelUp(PropertyState p, PropertyType type) {
    p.level++;
  }

  // ── Level Up ─────────────────────────────────────────────────────────────
  bool upgradeProp(int cityIndex, String propId) {
    final props = _state.cityProperties[cityIndex];
    if (props == null) return false;
    final p = props.firstWhere((x) => x.id == propId, orElse: () => throw StateError('not found'));
    final type = kPropertyTypes[p.typeIndex];
    final cost = type.priceAtLevel(p.level);
    if (_state.cash < cost) return false;
    _state.cash -= cost;
    _state.totalSpent += cost;
    p.level++;
    _checkAchievements();
    notifyListeners();
    return true;
  }

  // ── Yönetici ─────────────────────────────────────────────────────────────
  bool buyManager(int cityIndex, String propId) {
    final props = _state.cityProperties[cityIndex];
    if (props == null) return false;
    final p = props.firstWhere((x) => x.id == propId);
    if (p.hasManager) return false;
    final type = kPropertyTypes[p.typeIndex];
    final cost = type.managerCost(p.level);
    if (_state.cash < cost) return false;
    _state.cash -= cost;
    _state.totalSpent += cost;
    p.hasManager = true;
    notifyListeners();
    return true;
  }

  // ── Mülk Sat ─────────────────────────────────────────────────────────────
  void sellProperty(int cityIndex, String propId, {bool bankruptcy = false}) {
    final props = _state.cityProperties[cityIndex];
    if (props == null) return;
    final idx = props.indexWhere((x) => x.id == propId);
    if (idx < 0) return;
    final p = props[idx];
    final type = kPropertyTypes[p.typeIndex];
    final value = type.priceAtLevel(p.level) * (bankruptcy ? GameConstants.bankruptcySellPct : GameConstants.sellPct);
    _state.cash += value;
    _state.totalEarned += value;
    props.removeAt(idx);
    notifyListeners();
  }

  // ── Şehir Aç ─────────────────────────────────────────────────────────────
  bool unlockCity(int cityIndex) {
    final city = kCities[cityIndex];
    if (!city.canUnlock(_state.totalEarned, _state.prestigeCount)) return false;
    _state.unlockedCities.add(cityIndex);
    notifyListeners();
    return true;
  }

  void switchCity(int cityIndex) {
    if (!_state.unlockedCities.contains(cityIndex)) return;
    _state.currentCityIndex = cityIndex;
    notifyListeners();
  }

  // ── Boost ─────────────────────────────────────────────────────────────────
  void activateBoost() {
    _state.boostSecondsLeft += GameConstants.boostDurationSec;
    notifyListeners();
  }

  void activateInstantBoost() {
    _state.instantBoostActive = true;
    _state.instantBoostSecondsLeft = GameConstants.instantDurationSec;
    notifyListeners();
  }

  // ── Kredi ─────────────────────────────────────────────────────────────────
  void takeLoan(double amount) {
    _state.cash += amount;
    _state.loan += amount;
    _state.totalEarned += amount;
    notifyListeners();
  }

  bool repayLoan(double amount) {
    if (_state.cash < amount) return false;
    _state.cash -= amount;
    _state.loan = max(0, _state.loan - amount);
    notifyListeners();
    return true;
  }

  // ── Prestige ─────────────────────────────────────────────────────────────
  void prestige() {
    final mult = GameConstants.prestigeMultiplierBase +
        (_state.prestigeCount * GameConstants.prestigeMultiplierStep);
    _state.prestigeCount++;
    _state.prestigeMultiplier *= mult;

    // Sıfırla
    final oldAchievements = _state.unlockedAchievements;
    final oldStreak = _state.dailyStreak;
    final oldPrestigeCount = _state.prestigeCount;
    final oldMult = _state.prestigeMultiplier;

    _state = GameState(
      cash: GameConstants.startingCash * mult,
      prestigeCount: oldPrestigeCount,
      prestigeMultiplier: oldMult,
      unlockedAchievements: oldAchievements,
      dailyStreak: oldStreak,
    );

    _saveService.save(_state);
    notifyListeners();
  }

  // ── İflastan Kurtarma ────────────────────────────────────────────────────
  void rescueFromBankruptcy() {
    _state.cash = max(_state.cash, 5000);
    _state.totalBankruptcies++;
    _checkAchievements();
    notifyListeners();
  }

  // ── Olaylar ──────────────────────────────────────────────────────────────
  void _triggerRandomEvent() {
    if (_activeEvent != null) return;
    _activeEvent = kEvents[_rng.nextInt(kEvents.length)];
    _eventCountdownSec = _activeEvent!.timerSec;
    _eventCountdownTimer?.cancel();
    _eventCountdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      _eventCountdownSec--;
      if (_eventCountdownSec <= 0) {
        t.cancel();
        _resolveEventTimeout();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void resolveEvent(bool optionA) {
    if (_activeEvent == null) return;
    final event = _activeEvent!;
    _state.totalEvents++;
    _eventCountdownTimer?.cancel();

    // Efekt uygula
    if (optionA) {
      _applyEventEffect(event, true);
    } else {
      _applyEventEffect(event, false);
    }

    _activeEvent = null;
    _scheduleNextEvent();
    _checkAchievements();
    notifyListeners();
  }

  void _resolveEventTimeout() {
    if (_activeEvent == null) return;
    // Süre dolunca B seçeneği uygulanır
    _applyEventEffect(_activeEvent!, false);
    _activeEvent = null;
    _scheduleNextEvent();
    notifyListeners();
  }

  void _applyEventEffect(GameEvent event, bool optionA) {
    final outcome = optionA ? event.optionAOutcome : event.optionBOutcome;
    switch (outcome) {
      case EventOutcome.positive:
        _state.cash += _state.cash * 0.20; // +%20 nakit bonus
        break;
      case EventOutcome.negative:
        _state.cash -= _state.cash.abs() * 0.15; // -%15 nakit ceza
        break;
      case EventOutcome.neutral:
        break;
    }

    // Özel event efektleri
    switch (event.id) {
      case 'deprem_sigorta':
        if (!optionA) _state.cash -= _state.cash.abs() * 0.10;
        break;
      case 'kredi_firsati':
        if (optionA) takeLoan(_state.cash * 0.5);
        break;
      case 'imar_degisikligi':
        if (optionA) _state.cash -= 500000;
        break;
      case 'offshore_yatirim':
        if (optionA) {
          final win = _rng.nextBool();
          if (win) { _state.cash *= 10; } else { _state.cash *= 0.5; }
        }
        break;
      case 'vergi_denetimi':
        if (!optionA) {
          final win = _rng.nextBool();
          if (!win) _state.cash -= _state.cash.abs() * 0.20;
        }
        break;
    }
  }

  void _scheduleNextEvent() {
    _ticksSinceLastEvent = 0;
  }

  // ── Offline Kazanç ───────────────────────────────────────────────────────
  void _handleOfflineEarnings() {
    final lastSave = _state.lastSaveTime;
    if (lastSave == null) return;
    final diff = DateTime.now().difference(lastSave);
    final offlineSec = diff.inSeconds.clamp(0, GameConstants.maxOfflineHours * 3600);
    if (offlineSec < 10) return;

    // Sadece yöneticisi olan mülkler offline üretir
    double offlineIncome = 0;
    for (final props in _state.cityProperties.values) {
      for (final p in props) {
        if (p.hasManager && !p.isEmpty) {
          final type = kPropertyTypes[p.typeIndex];
          offlineIncome += type.incomeAtLevel(p.level) * offlineSec * _state.prestigeMultiplier * 0.5;
        }
      }
    }

    if (offlineIncome > 0) {
      _state.cash += offlineIncome;
      _state.totalEarned += offlineIncome;
    }
  }

  void collectOfflineWithAd(double multiplier) {
    // Reklam izlenince 2x offline (zaten eklendi, farkı ekle)
    final extra = _state.totalEarned * 0.01 * multiplier;
    _state.cash += extra;
    _state.totalEarned += extra;
    notifyListeners();
  }

  // ── Streak ───────────────────────────────────────────────────────────────
  void _handleDailyStreak() {
    final now = DateTime.now();
    final last = _state.lastLoginDate;
    _state.lastLoginDate = now;

    if (last == null) {
      _state.dailyStreak = 1;
      return;
    }

    final diff = now.difference(last).inDays;
    if (diff == 1) {
      _state.dailyStreak++;
    } else if (diff > 1) {
      _state.dailyStreak = 1;
    }
  }

  // ── Başarımlar ───────────────────────────────────────────────────────────
  void _checkAchievements() {
    _tryUnlock('ilk_adim', () => _state.cityProperties.values.any((list) => list.isNotEmpty));
    _tryUnlock('ilk_milyoner', () => _state.totalEarned >= 1000000);
    _tryUnlock('milyarder', () => _state.totalEarned >= 1000000000);
    _tryUnlock('para_makinesi', () => totalIncomePerSec >= 1000000);
    _tryUnlock('ev_sahibi', () => _state.unlockedPropertyTypes.length >= 5);
    _tryUnlock('landlord', () => _state.unlockedPropertyTypes.length >= 10);
    _tryUnlock('imparator', () => _state.unlockedPropertyTypes.length >= 12);
    _tryUnlock('istanbul_fatihi', () => (_state.cityProperties[0]?.length ?? 0) >= 8);
    _tryUnlock('vatansever', () => _state.unlockedCities.length >= 7);
    _tryUnlock('guclu_ayaga_kalk', () => _state.totalBankruptcies >= 1);
    _tryUnlock('uzay_baronu', () => _state.unlockedCities.contains(19));
    _tryUnlock('sabir', () => _state.dailyStreak >= 7);
    _tryUnlock('bagimli', () => _state.dailyStreak >= 30);
  }

  void _tryUnlock(String id, bool Function() condition) {
    if (_state.unlockedAchievements.contains(id)) return;
    if (!condition()) return;
    _state.unlockedAchievements.add(id);
    onAchievementUnlocked?.call(_achievementTitle(id));
    notifyListeners();
  }

  String _achievementTitle(String id) {
    const map = {
      'ilk_adim': '🏠 İlk Adım!',
      'ilk_milyoner': '💰 İlk Milyoner!',
      'milyarder': '💎 Milyarder!',
      'para_makinesi': '🤑 Para Makinesi!',
      'ev_sahibi': '🏘️ Ev Sahibi!',
      'landlord': '🏙️ Landlord!',
      'imparator': '👑 İmparator!',
      'istanbul_fatihi': '🌉 İstanbul Fatihi!',
      'vatansever': '🇹🇷 Vatansever!',
      'guclu_ayaga_kalk': '💪 Güçlü Ayağa Kalk!',
      'uzay_baronu': '🌕 Uzay Baronu!',
      'sabir': '⏰ Sabır...',
      'bagimli': '🔥 Bağımlı!',
    };
    return map[id] ?? id;
  }

  // ── Yardımcı ─────────────────────────────────────────────────────────────
  TenantType _randomTenant() {
    final types = TenantType.values;
    // Ağırlıklı — Aile ve Öğrenci daha sık
    final weights = [15, 30, 20, 15, 5, 5, 7, 3];
    int total = weights.fold(0, (a, b) => a + b);
    int r = _rng.nextInt(total);
    int cumulative = 0;
    for (int i = 0; i < weights.length; i++) {
      cumulative += weights[i];
      if (r < cumulative) return types[i];
    }
    return TenantType.aile;
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _saveTimer?.cancel();
    _eventTimer?.cancel();
    _eventCountdownTimer?.cancel();
    _saveService.save(_state);
    super.dispose();
  }
}
