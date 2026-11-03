import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../data/repositories/game_repository.dart';

/// Üst para & gelir header — premium hissettiren
class IncomeHeader extends StatefulWidget {
  const IncomeHeader({super.key});

  @override
  State<IncomeHeader> createState() => _IncomeHeaderState();
}

class _IncomeHeaderState extends State<IncomeHeader> {
  double _displayedCash = 0;
  double _targetCash = 0;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final s = repo.state;
    final isBankrupt = s.isBankrupt;
    final isCritical = s.isCritical;

    final cashColor = isBankrupt ? AppColors.danger
        : isCritical ? AppColors.warning
        : AppColors.gold;

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        decoration: BoxDecoration(
          color: AppColors.bg2,
          border: Border(
            bottom: BorderSide(color: AppColors.border1, width: 1),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Ana para satırı ──────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // SOL: Nakit
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('NAKİT', style: TextStyle(
                      color: AppColors.textMuted, fontSize: 9,
                      fontWeight: FontWeight.w800, letterSpacing: 1.5,
                    )),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('₺', style: TextStyle(
                          color: cashColor.withValues(alpha: 0.7),
                          fontSize: 16, fontWeight: FontWeight.w900,
                        )),
                        const SizedBox(width: 2),
                        Text(
                          NumberFormatter.format(s.cash),
                          style: TextStyle(
                            color: cashColor,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Nunito',
                            shadows: [
                              Shadow(color: cashColor.withValues(alpha: 0.3), blurRadius: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                // SAĞ: Gelir / sn + boost
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('GELİR / SN', style: TextStyle(
                      color: AppColors.textMuted, fontSize: 9,
                      fontWeight: FontWeight.w800, letterSpacing: 1.5,
                    )),
                    const SizedBox(height: 2),
                    Text(
                      NumberFormatter.formatPerSec(repo.totalIncomePerSec),
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 18, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                        shadows: [Shadow(color: Color(0x3300E676), blurRadius: 10)],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            // ── Alt satır: badges ─────────────────────────────────────────
            Row(
              children: [
                if (s.loan > 0)
                  _Badge(
                    emoji: '🏦',
                    label: 'Borç ${NumberFormatter.format(s.loan)}',
                    color: AppColors.danger,
                    bg: AppColors.dangerBg,
                  ),
                if (isCritical) ...[
                  const SizedBox(width: 6),
                  const _Badge(emoji: '⚠️', label: 'KRİTİK', color: AppColors.warning, bg: AppColors.warningBg),
                ],
                const Spacer(),
                if (s.isBoosted)
                  _Badge(
                    emoji: '🔥',
                    label: '2x ${NumberFormatter.formatDuration(s.boostSecondsLeft)}',
                    color: AppColors.gold,
                    bg: const Color(0xFF2A1900),
                  ),
                if (s.isInstantBoosted) ...[
                  const SizedBox(width: 6),
                  _Badge(
                    emoji: '⚡',
                    label: '10x ${NumberFormatter.formatDuration(s.instantBoostSecondsLeft)}',
                    color: AppColors.info,
                    bg: const Color(0xFF001525),
                  ),
                ],
                // Prestij rozetleri
                if (s.prestigeCount > 0) ...[
                  const SizedBox(width: 6),
                  _Badge(
                    emoji: '👑',
                    label: '${s.prestigeCount}x Prestij',
                    color: const Color(0xFFCE93D8),
                    bg: const Color(0xFF1A0025),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final Color bg;

  const _Badge({required this.emoji, required this.label, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 10)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
            color: color, fontSize: 10, fontWeight: FontWeight.w800, fontFamily: 'Nunito',
          )),
        ],
      ),
    );
  }
}
