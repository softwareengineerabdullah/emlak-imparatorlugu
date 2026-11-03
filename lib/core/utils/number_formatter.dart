import '../constants/game_constants.dart';

/// Para formatı: 2340500 → "2.34M₺"
class NumberFormatter {
  NumberFormatter._();

  static String format(double value) {
    if (value < 0) return '-${format(-value)}';
    if (value >= GameConstants.kKentilyon) return '${_fmt(value / GameConstants.kKentilyon)}Ke₺';
    if (value >= GameConstants.kKatrilyon) return '${_fmt(value / GameConstants.kKatrilyon)}Ka₺';
    if (value >= GameConstants.kTrilyon)   return '${_fmt(value / GameConstants.kTrilyon)}T₺';
    if (value >= GameConstants.kMilyar)    return '${_fmt(value / GameConstants.kMilyar)}Mr₺';
    if (value >= GameConstants.kMilyon)    return '${_fmt(value / GameConstants.kMilyon)}M₺';
    if (value >= GameConstants.kBin)       return '${_fmt(value / GameConstants.kBin)}B₺';
    return '${value.toInt()}₺';
  }

  static String formatPerSec(double perSec) => '${format(perSec)}/sn';

  static String formatCompact(double value) {
    if (value >= GameConstants.kTrilyon)   return '${_fmt(value / GameConstants.kTrilyon)}T';
    if (value >= GameConstants.kMilyar)    return '${_fmt(value / GameConstants.kMilyar)}Mr';
    if (value >= GameConstants.kMilyon)    return '${_fmt(value / GameConstants.kMilyon)}M';
    if (value >= GameConstants.kBin)       return '${_fmt(value / GameConstants.kBin)}B';
    return value.toInt().toString();
  }

  static String _fmt(double v) {
    if (v >= 100) return v.toStringAsFixed(0);
    if (v >= 10)  return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  static String formatDuration(int seconds) {
    if (seconds <= 0) return '0sn';
    if (seconds < 60) return '${seconds}sn';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m < 60) return s > 0 ? '${m}dk ${s}sn' : '${m}dk';
    final h = m ~/ 60;
    final rm = m % 60;
    return rm > 0 ? '${h}sa ${rm}dk' : '${h}sa';
  }

  static String formatMultiplier(double m) => '×${_fmt(m)}';
}
