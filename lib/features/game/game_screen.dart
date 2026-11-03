import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/number_formatter.dart';
import '../../data/repositories/game_repository.dart';
import '../../data/content/properties_data.dart';
import '../../data/models/property_model.dart';
import '../../painters/building_painter.dart';
import '../../painters/city_skyline_painter.dart';
import '../../painters/confetti_painter.dart';
import 'widgets/news_ticker.dart';
import 'widgets/event_card.dart';
import '../city_map/city_map_screen.dart';
import '../achievements/achievements_screen.dart';
import '../settings/settings_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {

  late AnimationController _skylineCtrl;  // sürekli bir animasyon (yıldız)
  late AnimationController _tabCtrl;

  // Floating coins
  final List<_Coin> _coins = [];

  // Confetti
  final List<ConfettiParticle> _confetti = generateParticles(50);
  bool _showConfetti = false;

  // Achievement queue
  final List<String> _ach = [];
  bool _achBusy = false;

  // Bottom tab state  
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _skylineCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
    _tabCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = context.read<GameRepository>();
      repo.onMoneyFloating = (amount, idx) {
        if (!mounted) return;
        setState(() {
          _coins.add(_Coin(amount: amount, id: DateTime.now().microsecondsSinceEpoch));
        });
      };
      repo.onAchievementUnlocked = (title) {
        if (!mounted) return;
        _ach.add(title);
        _drainAch();
      };
      repo.onBankruptcyTriggered = (_) {
        if (mounted) Navigator.of(context).pushNamed('/bankruptcy');
      };
    });
  }

  @override
  void dispose() {
    _skylineCtrl.dispose();
    _tabCtrl.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _drainAch() {
    if (_achBusy || _ach.isEmpty) return;
    _achBusy = true;
    final title = _ach.removeAt(0);
    setState(() => _showConfetti = true);
    Future.delayed(2.seconds, () { if (mounted) setState(() => _showConfetti = false); });
    final overlay = Overlay.of(context);
    late OverlayEntry e;
    e = OverlayEntry(builder: (_) => _AchToast(title: title, onDone: () {
      e.remove(); _achBusy = false;
      Future.delayed(600.ms, _drainAch);
    }));
    overlay.insert(e);
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final s = repo.state;
    final props = repo.currentProperties;
    final types = kPropertyTypes;
    final propIndices = props.map((p) => p.typeIndex).toList();
    final totalLevel = props.fold(0, (sum, p) => sum + p.level);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Stack(
        children: [
          // ── İçerik ────────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ── HEADER HUD ────────────────────────────────────────
                _HudBar(totalIncome: repo.totalIncomePerSec),
                // ── ŞEHİR SİLUETİ ─────────────────────────────────────
                AnimatedBuilder(
                  animation: _skylineCtrl,
                  builder: (_, __) => RepaintBoundary(
                    child: SizedBox(
                      height: 160,
                      child: CustomPaint(
                        painter: CitySkylinePainter(
                          propertyTypeIndices: propIndices,
                          totalLevel: totalLevel,
                          animProgress: _skylineCtrl.value,
                        ),
                        size: Size(MediaQuery.of(context).size.width, 160),
                      ),
                    ),
                  ),
                ),
                // ── HABER ─────────────────────────────────────────────
                const NewsTicker(),
                // ── İÇERİK (scroll) ───────────────────────────────────
                Expanded(
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Event card
                      if (repo.activeEvent != null)
                        SliverToBoxAdapter(
                          child: RepaintBoundary(
                            child: EventCard(
                              event: repo.activeEvent!,
                              countdown: repo.eventCountdown,
                              onOptionA: () => repo.resolveEvent(true),
                              onOptionB: () => repo.resolveEvent(false),
                            ),
                          ),
                        ),

                      // TAP butonu = ana kazanç
                      if (props.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                            child: _TapEarnButton(
                              incomePerTap: repo.totalIncomePerSec * 0.5,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                // Tüm yöneticisiz mülkleri tap'le
                                for (int i = 0; i < props.length; i++) {
                                  if (!props[i].hasManager) {
                                    repo.tapProperty(s.currentCityIndex, i);
                                  }
                                }
                              },
                            ),
                          ),
                        ),

                      // Reklam boost
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                          child: _BoostBanner(
                            isActive: s.isBoosted,
                            secondsLeft: s.boostSecondsLeft,
                            onTap: repo.activateBoost,
                          ),
                        ),
                      ),

                      // Mülk başlığı
                      if (props.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                            child: _SectionHeader(
                              title: '🏙️ EMPİREM',
                              sub: '${props.length} mülk aktif',
                            ),
                          ),
                        ),

                      // Mülk kartları — yatay scroll değil, BÜYÜK dikey kartlar
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => RepaintBoundary(
                              child: _TycoonPropertyCard(
                                key: ValueKey(props[i].id),
                                property: props[i],
                                cityIndex: s.currentCityIndex,
                              ),
                            ),
                            childCount: props.length,
                          ),
                        ),
                      ),

                      // Satın al başlığı
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
                          child: _SectionHeader(
                            title: '🛒 YENİ MÜLK AL',
                            sub: '${types.length - props.length} mülk mevcut',
                          ),
                        ),
                      ),

                      // Satın alma listesi
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final type = types[i];
                              final owned = props.any((p) => p.typeIndex == i);
                              if (owned) return null;
                              return RepaintBoundary(
                                child: _BuyPropertyRow(
                                  type: type,
                                  typeIndex: i,
                                  canAfford: s.cash >= type.basePrice,
                                  onBuy: () => repo.buyProperty(i),
                                ),
                              );
                            },
                            childCount: types.length,
                          ),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 90 + MediaQuery.of(context).padding.bottom,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Confetti ──────────────────────────────────────────────────
          if (_showConfetti)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: 2.seconds,
                    builder: (_, v, __) => CustomPaint(
                      painter: ConfettiPainter(v, _confetti),
                    ),
                  ),
                ),
              ),
            ),

          // ── Floating coins ────────────────────────────────────────────
          ..._coins.map((c) => _FloatingCoin(
            key: ValueKey(c.id),
            amount: c.amount,
            onDone: () {
              if (mounted) setState(() => _coins.remove(c));
            },
          )),

          // ── Bottom tab bar ────────────────────────────────────────────
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: RepaintBoundary(child: _BottomTabBar(
              current: _tab,
              onTap: (i) {
                setState(() => _tab = i);
                HapticFeedback.selectionClick();
                if (i == 1) Navigator.push(context, _slide(const CityMapScreen()));
                if (i == 2) Navigator.push(context, _slide(const AchievementsScreen()));
                if (i == 3) Navigator.push(context, _slide(const SettingsScreen()));
              },
            )),
          ),
        ],
      ),
    );
  }

  Route _slide(Widget p) => PageRouteBuilder(
    pageBuilder: (_, __, ___) => p,
    transitionsBuilder: (_, a, __, child) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 300),
  );
}

// ── HUD BAR ───────────────────────────────────────────────────────────────

class _HudBar extends StatelessWidget {
  final double totalIncome;
  const _HudBar({required this.totalIncome});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final s = repo.state;
    final isCrit = s.isCritical;
    final cashColor = s.isBankrupt ? AppColors.danger
        : isCrit ? AppColors.warning : AppColors.gold;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      decoration: const BoxDecoration(
        color: Color(0xFF050E1C),
        border: Border(bottom: BorderSide(color: Color(0x15FFFFFF))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Taç ikonu
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGrad,
              boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 10)],
            ),
            child: const Center(child: Text('👑', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 10),
          // Nakit
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  NumberFormatter.format(s.cash),
                  style: TextStyle(
                    color: cashColor,
                    fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                    shadows: [Shadow(color: cashColor.withValues(alpha: 0.4), blurRadius: 10)],
                  ),
                ),
                if (isCrit)
                  const Text('⚠️ Kritik!', style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.w800))
                else
                  Text('₺${NumberFormatter.formatPerSec(totalIncome)}/sn',
                    style: const TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          // Prestij + Boost badges
          if (s.isBoosted)
            _HudBadge(label: '🔥 ${NumberFormatter.formatDuration(s.boostSecondsLeft)}', color: AppColors.gold),
          if (s.prestigeCount > 0) ...[
            const SizedBox(width: 6),
            _HudBadge(label: '×${s.prestigeCount} Prestij', color: const Color(0xFFCE93D8)),
          ],
        ],
      ),
    );
  }
}

class _HudBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _HudBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(label, style: TextStyle(
      color: color, fontSize: 10, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
    )),
  );
}

// ── TAP EARN BUTTON ───────────────────────────────────────────────────────

class _TapEarnButton extends StatefulWidget {
  final double incomePerTap;
  final VoidCallback onTap;
  const _TapEarnButton({required this.incomePerTap, required this.onTap});

  @override
  State<_TapEarnButton> createState() => _TapEarnButtonState();
}

class _TapEarnButtonState extends State<_TapEarnButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(CurvedAnimation(parent: _c, curve: Curves.easeIn));
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _c.forward(),
        onTapUp: (_) { _c.reverse(); widget.onTap(); },
        onTapCancel: () => _c.reverse(),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C4DFF), Color(0xFF651FFF), Color(0xFF4A00E0)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: const Color(0xFF7C4DFF).withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('👆', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('HEMEN KAZAN', style: TextStyle(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                  )),
                  Text(
                    '+${NumberFormatter.format(widget.incomePerTap)} mülk başına',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── BOOST BANNER ──────────────────────────────────────────────────────────

class _BoostBanner extends StatefulWidget {
  final bool isActive;
  final int secondsLeft;
  final VoidCallback onTap;
  const _BoostBanner({required this.isActive, required this.secondsLeft, required this.onTap});

  @override
  State<_BoostBanner> createState() => _BoostBannerState();
}

class _BoostBannerState extends State<_BoostBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.isActive ? null : () { HapticFeedback.mediumImpact(); widget.onTap(); },
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, __) => Container(
          height: 58,
          decoration: BoxDecoration(
            gradient: widget.isActive
                ? const LinearGradient(colors: [Color(0xFF0D3B0D), Color(0xFF1A5C1A)])
                : const LinearGradient(colors: [Color(0xFFE65100), Color(0xFFFF6D00), Color(0xFFFFAB00)]),
            borderRadius: BorderRadius.circular(16),
            boxShadow: !widget.isActive ? [
              BoxShadow(
                color: const Color(0xFFFF6D00).withValues(alpha: 0.3 + _pulse.value * 0.3),
                blurRadius: 12 + _pulse.value * 8,
                spreadRadius: _pulse.value * 2,
              ),
            ] : null,
            border: Border.all(
              color: widget.isActive
                  ? AppColors.success.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.isActive ? '🔥' : '📺', style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isActive
                        ? '2× Boost Aktif!'
                        : 'Reklam İzle — 2× Boost Kazan',
                    style: TextStyle(
                      color: widget.isActive ? AppColors.success : Colors.black,
                      fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                    ),
                  ),
                  Text(
                    widget.isActive
                        ? '${NumberFormatter.formatDuration(widget.secondsLeft)} kaldı'
                        : '1 saatlik gelir artışı',
                    style: TextStyle(
                      color: widget.isActive ? AppColors.success.withValues(alpha: 0.7) : Colors.black54,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── TYCOON PROPERTY CARD ──────────────────────────────────────────────────

class _TycoonPropertyCard extends StatefulWidget {
  final PropertyState property;
  final int cityIndex;
  const _TycoonPropertyCard({super.key, required this.property, required this.cityIndex});

  @override
  State<_TycoonPropertyCard> createState() => _TycoonPropertyCardState();
}

class _TycoonPropertyCardState extends State<_TycoonPropertyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() { _glow.dispose(); super.dispose(); }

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
    final income = type.incomeAtLevel(p.level) * (tenant?.rentMultiplier ?? 1.0) * s.activeMultiplier;
    final upgradeCost = type.priceAtLevel(p.level);
    final canUp = s.cash >= upgradeCost;

    // Milestone
    int? nextM;
    int prevM = 1;
    for (final m in [10, 25, 50, 100, 200, 500]) {
      if (p.level < m) { nextM = m; break; }
      prevM = m;
    }
    final mpct = nextM != null
        ? ((p.level - prevM) / (nextM - prevM)).clamp(0.0, 1.0)
        : 1.0;

    return AnimatedBuilder(
      animation: _glow,
      builder: (_, child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.bg2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: canUp
                ? grad[1].withValues(alpha: 0.35 + _glow.value * 0.35)
                : AppColors.border0,
            width: canUp ? 1.5 : 1,
          ),
          boxShadow: canUp
              ? [BoxShadow(
                  color: grad[0].withValues(alpha: 0.15 + _glow.value * 0.2),
                  blurRadius: 18 + _glow.value * 10,
                  offset: const Offset(0, 4),
                )]
              : [const BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 3))],
        ),
        child: child,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Renkli bölüm (üst %50) ──────────────────────────────────
          Container(
            height: 110,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [grad[0], grad[1]],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
            ),
            child: Row(
              children: [
                // Bina büyük
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    width: 86, height: 86,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white24),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: BuildingPainter(
                          typeIndex: p.typeIndex,
                          color: Colors.white,
                          colorDark: Colors.white60,
                        ),
                      ),
                    ),
                  ),
                ),
                // Bilgi
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(type.name, style: const TextStyle(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900,
                              fontFamily: 'Nunito',
                              shadows: [Shadow(blurRadius: 4, color: Colors.black38)],
                            ))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black38,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('Lv.${p.level}', style: const TextStyle(
                                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900,
                                fontFamily: 'Nunito',
                              )),
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                        // Gelir — büyük
                        Row(
                          children: [
                            const Text('💵 ', style: TextStyle(fontSize: 16)),
                            Flexible(child: Text(
                              NumberFormatter.formatPerSec(income),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                                shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                              ),
                            )),
                          ],
                        ),
                        // Kiracı + AUTO
                        Row(
                          children: [
                            if (tenant != null) ...[
                              Text('${tenant.emoji} ${tenant.label}', style: const TextStyle(
                                color: Colors.white70, fontSize: 11,
                              )),
                              Text(' ${tenant.rentMultiplier}x', style: TextStyle(
                                color: tenant.rentMultiplier >= 1.5 ? Colors.greenAccent : Colors.white54,
                                fontSize: 10, fontWeight: FontWeight.w800,
                              )),
                            ],
                            if (p.hasManager) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black38,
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
                ),
              ],
            ),
          ),

          // ── Alt bölüm (butonlar) ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                // Milestone çubuğu
                if (nextM != null) ...[
                  Row(
                    children: [
                      Text('🎯 Lv.$nextM bonusu', style: TextStyle(
                        color: mpct > 0.8 ? AppColors.gold : AppColors.textMuted,
                        fontSize: 10, fontWeight: FontWeight.w700,
                      )),
                      const Spacer(),
                      Text('${(mpct * 100).toInt()}%', style: TextStyle(
                        color: mpct > 0.8 ? AppColors.gold : AppColors.textMuted,
                        fontSize: 10, fontWeight: FontWeight.w800,
                      )),
                    ],
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: mpct,
                      backgroundColor: AppColors.bg0,
                      valueColor: AlwaysStoppedAnimation(mpct > 0.8 ? AppColors.gold : grad[1]),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                // Yükselt butonu (tam genişlik, büyük)
                GestureDetector(
                  onTap: canUp ? () {
                    HapticFeedback.mediumImpact();
                    repo.upgradeProp(widget.cityIndex, p.id);
                  } : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: canUp
                          ? LinearGradient(colors: [grad[0], grad[1]], begin: Alignment.centerLeft, end: Alignment.centerRight)
                          : null,
                      color: canUp ? null : AppColors.bg3,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: canUp ? [BoxShadow(
                        color: grad[0].withValues(alpha: 0.35),
                        blurRadius: 12, offset: const Offset(0, 4),
                      )] : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(canUp ? '⬆' : '🔒', style: const TextStyle(fontSize: 18, color: Colors.white)),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              canUp ? 'YÜKSELT' : 'YETERSİZ BAKİYE',
                              style: TextStyle(
                                color: canUp ? Colors.white : AppColors.textMuted,
                                fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                              ),
                            ),
                            Text(
                              NumberFormatter.format(upgradeCost),
                              style: TextStyle(
                                color: canUp ? Colors.white70 : AppColors.textMuted,
                                fontSize: 11, fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Yönetici (küçük)
                if (!p.hasManager) ...[
                  GestureDetector(
                    onTap: s.cash >= type.managerCost(p.level) ? () {
                      HapticFeedback.lightImpact();
                      repo.buyManager(widget.cityIndex, p.id);
                    } : null,
                    child: Container(
                      width: double.infinity,
                      height: 38,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: s.cash >= type.managerCost(p.level)
                              ? AppColors.gold.withValues(alpha: 0.5)
                              : AppColors.border0,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.bg3,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👔', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text('Yönetici Al — ${NumberFormatter.format(type.managerCost(p.level))}',
                            style: TextStyle(
                              color: s.cash >= type.managerCost(p.level) ? AppColors.gold : AppColors.textMuted,
                              fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'Nunito',
                            )),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── BUY PROPERTY ROW ──────────────────────────────────────────────────────

class _BuyPropertyRow extends StatelessWidget {
  final PropertyType type;
  final int typeIndex;
  final bool canAfford;
  final VoidCallback onBuy;

  const _BuyPropertyRow({required this.type, required this.typeIndex, required this.canAfford, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final grad = AppColors.propertyGrad(typeIndex);
    return GestureDetector(
      onTap: canAfford ? () { HapticFeedback.mediumImpact(); onBuy(); } : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: canAfford ? AppColors.bg3 : AppColors.bg2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: canAfford ? grad[1].withValues(alpha: 0.4) : AppColors.border0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [grad[0], grad[1]]),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(6),
              child: CustomPaint(painter: BuildingPainter(typeIndex: typeIndex, color: Colors.white, colorDark: Colors.white60)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.name, style: TextStyle(
                    color: canAfford ? AppColors.textPrimary : AppColors.textMuted,
                    fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Nunito',
                  )),
                  Text('${NumberFormatter.formatPerSec(type.baseIncomePerSec)} gelir',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: canAfford ? LinearGradient(colors: [grad[0], grad[1]]) : null,
                color: canAfford ? null : AppColors.bg3,
                borderRadius: BorderRadius.circular(12),
                boxShadow: canAfford ? [BoxShadow(color: grad[0].withValues(alpha: 0.4), blurRadius: 8)] : null,
              ),
              child: Text(NumberFormatter.format(type.basePrice), style: TextStyle(
                color: canAfford ? Colors.white : AppColors.textMuted,
                fontSize: 12, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
              )),
            ),
          ],
        ),
      ),
    );
  }
}

// ── SECTION HEADER ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title, sub;
  const _SectionHeader({required this.title, required this.sub});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(title, style: const TextStyle(
        color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w900,
        fontFamily: 'Nunito', letterSpacing: 0.5,
      )),
      const Spacer(),
      Text(sub, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
    ],
  );
}

// ── BOTTOM TAB BAR ────────────────────────────────────────────────────────

class _BottomTabBar extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomTabBar({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const tabs = [('🏠', 'Oyun'), ('🌍', 'Şehirler'), ('🏆', 'Başarımlar'), ('⚙️', 'Ayarlar')];
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF050E1C),
        border: const Border(top: BorderSide(color: Color(0x20FFFFFF))),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 30, offset: const Offset(0, -5))],
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final sel = current == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(fontSize: sel ? 26 : 22),
                      child: Text(tabs[i].$1),
                    ),
                    const SizedBox(height: 2),
                    Text(tabs[i].$2, style: TextStyle(
                      color: sel ? AppColors.gold : AppColors.textMuted,
                      fontSize: 10, fontWeight: sel ? FontWeight.w900 : FontWeight.w500,
                      fontFamily: 'Nunito',
                    )),
                    const SizedBox(height: 2),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: sel ? 20 : 0, height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── FLOATING COIN ─────────────────────────────────────────────────────────

class _FloatingCoin extends StatefulWidget {
  final double amount;
  final VoidCallback onDone;
  const _FloatingCoin({super.key, required this.amount, required this.onDone});

  @override
  State<_FloatingCoin> createState() => _FloatingCoinState();
}

class _FloatingCoinState extends State<_FloatingCoin>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  final _rng = math.Random();
  late double _dx;

  @override
  void initState() {
    super.initState();
    _dx = (_rng.nextDouble() - 0.5) * 80;
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _c.forward().then((_) => widget.onDone());
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final y = -100 * Curves.easeOut.transform(_c.value);
        final op = _c.value < 0.7 ? 1.0 : (1 - _c.value) / 0.3;
        return Positioned(
          left: MediaQuery.of(context).size.width / 2 + _dx - 30,
          top: MediaQuery.of(context).size.height * 0.55 + y,
          child: Opacity(
            opacity: op.clamp(0, 1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: AppColors.goldGrad,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 8)],
              ),
              child: Text(
                '+${NumberFormatter.format(widget.amount)}',
                style: const TextStyle(
                  color: Colors.black, fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'Nunito',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── ACHIEVEMENT TOAST ─────────────────────────────────────────────────────

class _AchToast extends StatefulWidget {
  final String title;
  final VoidCallback onDone;
  const _AchToast({required this.title, required this.onDone});

  @override
  State<_AchToast> createState() => _AchToastState();
}

class _AchToastState extends State<_AchToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: 3.seconds);
    _c.forward().then((_) => widget.onDone());
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 50,
      left: 16, right: 16,
      child: IgnorePointer(
        child: Material(
          color: Colors.transparent,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = _c.value;
              final slide = t < 0.12 ? (t / 0.12 - 1) * 30.0 : 0.0;
              final op = t < 0.08 ? t / 0.08 : t > 0.85 ? (1 - t) / 0.15 : 1.0;
              return Transform.translate(
                offset: Offset(0, slide),
                child: Opacity(
                  opacity: op.clamp(0, 1),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bg3,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderGold, width: 1.5),
                      boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 24)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGrad,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(child: Text('🎖️', style: TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('BAŞARIM KAZANILDI!', style: TextStyle(
                              color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900,
                              letterSpacing: 1, fontFamily: 'Nunito',
                            )),
                            Text(widget.title, style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 15,
                              fontWeight: FontWeight.w800, fontFamily: 'Nunito',
                            )),
                          ],
                        )),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Coin {
  final double amount;
  final int id;
  _Coin({required this.amount, required this.id});
}
