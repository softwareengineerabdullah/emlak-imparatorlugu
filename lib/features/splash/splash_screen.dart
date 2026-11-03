import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _starCtrl;

  @override
  void initState() {
    super.initState();
    _starCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/game');
      }
    });
  }

  @override
  void dispose() {
    _starCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Arka plan gradient
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.2,
                colors: [Color(0xFF1A2E50), AppColors.bgDark],
              ),
            ),
          ),
          // Yıldız parıltıları
          ...List.generate(20, (i) => _StarParticle(ctrl: _starCtrl, index: i)),
          // Ana içerik
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Taç
                const Text('👑', style: TextStyle(fontSize: 48))
                    .animate()
                    .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 600.ms, curve: Curves.elasticOut)
                    .fadeIn(duration: 400.ms),
                const SizedBox(height: 16),
                // Logo / başlık
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Color(0xFFFFF176), Color(0xFFFFD700), Color(0xFFFF8C00)],
                  ).createShader(r),
                  child: const Text(
                    'EMLAK',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Nunito',
                      letterSpacing: 6,
                    ),
                  ),
                )
                    .animate(delay: 200.ms)
                    .slideY(begin: 0.3, duration: 700.ms, curve: Curves.easeOut)
                    .fadeIn(duration: 500.ms),
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
                  ).createShader(r),
                  child: const Text(
                    'İMPARATORLUĞU',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Nunito',
                      letterSpacing: 4,
                    ),
                  ),
                )
                    .animate(delay: 400.ms)
                    .slideY(begin: 0.3, duration: 700.ms, curve: Curves.easeOut)
                    .fadeIn(duration: 500.ms),
                const SizedBox(height: 12),
                // Şehir silueti (custom painter)
                SizedBox(
                  width: 280,
                  height: 70,
                  child: CustomPaint(painter: _SkylinePainter()),
                )
                    .animate(delay: 500.ms)
                    .slideY(begin: 0.5, duration: 800.ms, curve: Curves.easeOut)
                    .fadeIn(duration: 600.ms),
                const SizedBox(height: 40),
                // Alt yükleniyor
                const _LoadingDots()
                    .animate(delay: 900.ms)
                    .fadeIn(duration: 400.ms),
                const SizedBox(height: 20),
                // Tolak Studio
                const Text(
                  'by Tolak Studio',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ).animate(delay: 1000.ms).fadeIn(duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Yükleniyor animasyonu ─────────────────────────────────────────────────

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with TickerProviderStateMixin {
  late List<AnimationController> _ctrls;

  @override
  void initState() {
    super.initState();
    _ctrls = List.generate(3, (i) {
      final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) c.repeat(reverse: true);
      });
      return c;
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) => AnimatedBuilder(
        animation: _ctrls[i],
        builder: (_, __) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8 + _ctrls[i].value * 10,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.4 + _ctrls[i].value * 0.6),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      )),
    );
  }
}

// ── Şehir silueti ────────────────────────────────────────────────────────

class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    // Siluet binaları
    _addBuilding(path, 0,   size.height * 0.6,  30, size.height);
    _addBuilding(path, 30,  size.height * 0.3,  25, size.height);
    _addBuilding(path, 55,  size.height * 0.5,  35, size.height);
    _addBuilding(path, 90,  size.height * 0.15, 20, size.height);
    _addBuilding(path, 110, size.height * 0.4,  18, size.height);
    _addBuilding(path, 128, size.height * 0.6,  22, size.height);
    _addBuilding(path, 150, size.height * 0.25, 30, size.height);
    _addBuilding(path, 180, size.height * 0.45, 25, size.height);
    _addBuilding(path, 205, size.height * 0.1,  22, size.height);
    _addBuilding(path, 227, size.height * 0.4,  28, size.height);
    _addBuilding(path, 255, size.height * 0.55, 25, size.height);
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint..color = const Color(0xFFFFD700).withValues(alpha: 0.7));
  }

  void _addBuilding(Path p, double x, double top, double w, double bottom) {
    p.lineTo(x, bottom);
    p.lineTo(x, top);
    p.lineTo(x + w, top);
    p.lineTo(x + w, bottom);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ── Yıldız parçacığı ─────────────────────────────────────────────────────

class _StarParticle extends StatelessWidget {
  final AnimationController ctrl;
  final int index;

  const _StarParticle({required this.ctrl, required this.index});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final x = (index * 137.5) % size.width;
    final y = (index * 97.3) % size.height;
    final delay = (index * 0.15) % 1.0;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = ((ctrl.value + delay) % 1.0);
        final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;
        return Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: opacity * 0.8,
            child: Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold,
              ),
            ),
          ),
        );
      },
    );
  }
}
