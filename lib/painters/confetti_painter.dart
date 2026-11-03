import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Ekranda yukarı uçan para animasyonu
class FloatingMoney extends StatefulWidget {
  final double amount;
  final Offset startOffset;
  final VoidCallback onComplete;

  const FloatingMoney({
    super.key,
    required this.amount,
    required this.startOffset,
    required this.onComplete,
  });

  @override
  State<FloatingMoney> createState() => _FloatingMoneyState();
}

class _FloatingMoneyState extends State<FloatingMoney>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _y;
  late Animation<double> _opacity;
  late Animation<double> _scale;
  final _rng = Random();
  late double _dx;

  @override
  void initState() {
    super.initState();
    _dx = (_rng.nextDouble() - 0.5) * 60;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _y = Tween<double>(begin: 0, end: -100).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_ctrl);
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.2), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 80),
    ]).animate(_ctrl);
    _ctrl.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Positioned(
        left: widget.startOffset.dx + _dx,
        top: widget.startOffset.dy + _y.value,
        child: Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.5), blurRadius: 10)],
              ),
              child: Text(
                '+${_fmt(widget.amount)}',
                style: const TextStyle(
                  color: Colors.black,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1e9)  return '${(v/1e9).toStringAsFixed(1)}Mr₺';
    if (v >= 1e6)  return '${(v/1e6).toStringAsFixed(1)}M₺';
    if (v >= 1000) return '${(v/1000).toStringAsFixed(1)}B₺';
    return '${v.toStringAsFixed(0)}₺';
  }
}

/// Confetti patlaması
class ConfettiPainter extends CustomPainter {
  final double progress; // 0..1
  final List<ConfettiParticle> particles;

  ConfettiPainter(this.progress, this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final paint = Paint()..color = p.color.withValues(alpha: (1 - progress).clamp(0, 1));
      canvas.save();
      canvas.translate(
        p.x * size.width + p.vx * progress * size.width,
        p.y * size.height + p.vy * progress * size.height,
      );
      canvas.rotate(p.rotation * progress * 6.28);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.progress != progress;
}

class ConfettiParticle {
  final double x, y, vx, vy, size, rotation;
  final Color color;
  ConfettiParticle(this.x, this.y, this.vx, this.vy, this.size, this.rotation, this.color);
}

List<ConfettiParticle> generateParticles(int count) {
  final rng = Random();
  final colors = [AppColors.gold, AppColors.accent, AppColors.success, AppColors.info, Colors.white];
  return List.generate(count, (_) => ConfettiParticle(
    rng.nextDouble(),
    rng.nextDouble() * 0.4,
    (rng.nextDouble() - 0.5) * 0.5,
    rng.nextDouble() * 0.6 + 0.2,
    rng.nextDouble() * 12 + 6,
    rng.nextDouble() * 6.28,
    colors[rng.nextInt(colors.length)],
  ));
}
