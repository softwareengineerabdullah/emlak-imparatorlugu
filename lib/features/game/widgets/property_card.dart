import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/game_constants.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../data/content/properties_data.dart';
import '../../../data/models/property_model.dart';
import '../../../painters/building_painter.dart';

/// Premium tycoon oyunu hissettiren mülk kartı
class PropertyCard extends StatefulWidget {
  final PropertyState property;
  final int cityIndex;

  const PropertyCard({super.key, required this.property, required this.cityIndex});

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapCtrl;
  late Animation<double> _tapScale;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _tapScale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _tapCtrl, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _tapCtrl.forward();
  void _onTapUp(_) => _tapCtrl.reverse();
  void _onTapCancel() => _tapCtrl.reverse();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final s = repo.state;
    final p = widget.property;
    final type = kPropertyTypes[p.typeIndex];
    final grad = AppColors.propertyGrad(p.typeIndex);
    final tenant = p.tenantType != null
        ? kTenantConfigs.firstWhere((t) => t.type == p.tenantType)
        : null;
    final tenantMult = tenant?.rentMultiplier ?? 1.0;
    final income = type.incomeAtLevel(p.level) * tenantMult * s.activeMultiplier;
    final upgradeCost = type.priceAtLevel(p.level);
    final canUpgrade = s.cash >= upgradeCost;
    final managerCost = type.managerCost(p.level);
    final canManager = s.cash >= managerCost && !p.hasManager;

    // Milestone hesabı
    int? nextMilestone;
    int prevMilestone = 1;
    for (final m in [10, 25, 50, 100, 200, 500, 1000]) {
      if (p.level < m) { nextMilestone = m; break; }
      prevMilestone = m;
    }
    final milestoneProgress = nextMilestone != null
        ? ((p.level - prevMilestone) / (nextMilestone - prevMilestone)).clamp(0.0, 1.0)
        : 1.0;
    final nearMilestone = nextMilestone != null && p.level >= nextMilestone - 2;

    return RepaintBoundary(
      child: ScaleTransition(
        scale: _tapScale,
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: () {
            if (!p.hasManager) {
              HapticFeedback.lightImpact();
              repo.tapProperty(widget.cityIndex, repo.currentProperties.indexOf(p));
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.bg2,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: p.hasManager
                    ? grad[1].withValues(alpha: 0.50)
                    : AppColors.border0,
                width: p.hasManager ? 1.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: grad[0].withValues(alpha: p.hasManager ? 0.18 : 0.08),
                  blurRadius: p.hasManager ? 24 : 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Renkli üst başlık bandı ──────────────────────────────
                _CardHeader(
                  type: type,
                  property: p,
                  grad: grad,
                  income: income,
                  tenant: tenant,
                  nearMilestone: nearMilestone,
                  nextMilestone: nextMilestone,
                ),
                // ── Alt buton alanı ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    children: [
                      // Milestone progress
                      if (nextMilestone != null) ...[
                        _MilestoneBar(
                          progress: milestoneProgress,
                          nextMilestone: nextMilestone!,
                          color: grad[1],
                          near: nearMilestone,
                        ),
                        const SizedBox(height: 10),
                      ],
                      // Butonlar
                      Row(
                        children: [
                          // YÜKSELT
                          Expanded(
                            flex: 3,
                            child: _GameButton(
                              label: '⬆ YÜKSELT',
                              subLabel: NumberFormatter.format(upgradeCost),
                              enabled: canUpgrade,
                              gradColors: canUpgrade ? grad : null,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                repo.upgradeProp(widget.cityIndex, p.id);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          // YÖNETİCİ veya AUTO badge
                          if (!p.hasManager)
                            Expanded(
                              flex: 2,
                              child: _GameButton(
                                label: '👔 AUTO',
                                subLabel: NumberFormatter.format(managerCost),
                                enabled: canManager,
                                gradColors: canManager
                                    ? [AppColors.bg4, AppColors.bg3]
                                    : null,
                                borderColor: canManager
                                    ? AppColors.gold.withValues(alpha: 0.5)
                                    : AppColors.border1,
                                labelColor: canManager ? AppColors.gold : AppColors.textMuted,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  repo.buyManager(widget.cityIndex, p.id);
                                },
                              ),
                            )
                          else
                            Expanded(
                              flex: 2,
                              child: Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  color: grad[0].withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: grad[1].withValues(alpha: 0.4)),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('✓ AUTO', style: TextStyle(
                                      color: grad[1], fontSize: 11, fontWeight: FontWeight.w900,
                                    )),
                                    const Text('Aktif', style: TextStyle(
                                      color: AppColors.textMuted, fontSize: 9,
                                    )),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Renkli Header ─────────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  final PropertyType type;
  final PropertyState property;
  final List<Color> grad;
  final double income;
  final TenantConfig? tenant;
  final bool nearMilestone;
  final int? nextMilestone;

  const _CardHeader({
    required this.type, required this.property, required this.grad,
    required this.income, required this.tenant, required this.nearMilestone,
    required this.nextMilestone,
  });

  @override
  Widget build(BuildContext context) {
    final p = property;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [grad[0], grad[1].withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Bina çizimi
          RepaintBoundary(
            child: Container(
              width: 76,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(6),
              child: CustomPaint(
                painter: BuildingPainter(
                  typeIndex: p.typeIndex,
                  color: grad[1],
                  colorDark: grad[0],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // İsim + level
                Row(
                  children: [
                    Expanded(
                      child: Text(type.name, style: const TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900,
                        fontFamily: 'Nunito',
                        shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                      )),
                    ),
                    // Level badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: nearMilestone
                            ? Colors.amber.withValues(alpha: 0.9)
                            : Colors.black26,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Lv.${p.level}',
                        style: TextStyle(
                          color: nearMilestone ? Colors.black : Colors.white,
                          fontSize: 11, fontWeight: FontWeight.w900,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Gelir/sn — büyük ve net
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      const Text('💵', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      Text(
                        NumberFormatter.formatPerSec(income),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Nunito',
                          shadows: [Shadow(color: Colors.black38, blurRadius: 6)],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                // Alt satır: kiracı + auto badge
                Row(
                  children: [
                    if (tenant != null) ...[
                      Text(tenant!.emoji, style: const TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(tenant!.label, style: const TextStyle(
                        color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600,
                      )),
                      Text(' ${tenant!.rentMultiplier}x', style: TextStyle(
                        color: tenant!.rentMultiplier >= 1.5
                            ? Colors.greenAccent
                            : Colors.white54,
                        fontSize: 10, fontWeight: FontWeight.w800,
                      )),
                    ],
                    if (p.hasManager) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('👔 AUTO', style: TextStyle(
                          color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w900,
                        )),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Milestone progress bar ────────────────────────────────────────────────

class _MilestoneBar extends StatelessWidget {
  final double progress;
  final int nextMilestone;
  final Color color;
  final bool near;

  const _MilestoneBar({
    required this.progress, required this.nextMilestone,
    required this.color, required this.near,
  });

  @override
  Widget build(BuildContext context) {
    final bonusMult = GameConstants.levelBonuses[nextMilestone];
    return Column(
      children: [
        Row(
          children: [
            Text('🎯 Bonus: Lv.$nextMilestone', style: TextStyle(
              color: near ? AppColors.gold : AppColors.textMuted,
              fontSize: 10, fontWeight: FontWeight.w700,
            )),
            const Spacer(),
            if (bonusMult != null)
              Text('×${bonusMult.toStringAsFixed(0)}', style: TextStyle(
                color: near ? AppColors.gold : AppColors.textMuted,
                fontSize: 10, fontWeight: FontWeight.w900,
              )),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: AppColors.bg0,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: near
                        ? [AppColors.goldDark, AppColors.gold]
                        : [color.withValues(alpha: 0.6), color],
                  ),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: near
                      ? [BoxShadow(color: AppColors.goldGlow, blurRadius: 8)]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Oyun butonu ───────────────────────────────────────────────────────────

class _GameButton extends StatelessWidget {
  final String label;
  final String subLabel;
  final bool enabled;
  final List<Color>? gradColors;
  final Color? borderColor;
  final Color? labelColor;
  final VoidCallback onTap;

  const _GameButton({
    required this.label,
    required this.subLabel,
    required this.enabled,
    this.gradColors,
    this.borderColor,
    this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: enabled && gradColors != null
              ? LinearGradient(colors: gradColors!, begin: Alignment.topLeft, end: Alignment.bottomRight)
              : null,
          color: enabled && gradColors == null ? AppColors.bg4 : AppColors.bg2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor ?? (enabled ? Colors.white12 : AppColors.border0),
          ),
          boxShadow: enabled && gradColors != null
              ? [BoxShadow(
                  color: gradColors![0].withValues(alpha: 0.3),
                  blurRadius: 12, offset: const Offset(0, 3),
                )]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: enabled
                    ? (labelColor ?? Colors.white)
                    : AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                fontFamily: 'Nunito',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subLabel,
              style: TextStyle(
                color: enabled
                    ? Colors.white70
                    : AppColors.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                fontFamily: 'Nunito',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
