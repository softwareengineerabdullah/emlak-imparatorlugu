import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Şehir silueti — sahip olduğun mülklere göre büyüyen skyline
class CitySkylinePainter extends CustomPainter {
  final List<int> propertyTypeIndices; // hangi tür mülklere sahipsin
  final int totalLevel;                // toplam level = bina boyutu
  final double animProgress;           // 0..1 salınım animasyonu

  CitySkylinePainter({
    required this.propertyTypeIndices,
    required this.totalLevel,
    required this.animProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawSky(canvas, size);
    _drawBuildings(canvas, size);
    _drawGround(canvas, size);
    _drawStars(canvas, size);
  }

  void _drawSky(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF010B18), Color(0xFF04193A), Color(0xFF0C2E5C)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawStars(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    for (int i = 0; i < 30; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.4;
      final r = rng.nextDouble() * 1.5 + 0.5;
      final twinkle = math.sin(animProgress * math.pi * 2 + i) * 0.3 + 0.7;
      canvas.drawCircle(Offset(x, y), r, paint..color = Colors.white.withValues(alpha: 0.5 * twinkle));
    }
  }

  void _drawBuildings(Canvas canvas, Size size) {
    if (propertyTypeIndices.isEmpty) {
      _drawDefaultSkyline(canvas, size);
      return;
    }

    final buildingCount = math.min(propertyTypeIndices.length + 3, 10);
    final seed = propertyTypeIndices.fold<int>(0, (a, b) => a + b);
    final rng = math.Random(seed);
    final maxBuildingH = size.height * 0.72;
    final minBuildingH = size.height * 0.25;
    final groundY = size.height * 0.92;

    // Bina genişlikleri
    final totalWidth = size.width;
    final bWidth = totalWidth / buildingCount;

    for (int i = 0; i < buildingCount; i++) {
      final typeIdx = i < propertyTypeIndices.length
          ? propertyTypeIndices[i]
          : rng.nextInt(12);
      final grad = AppColors.propertyGrad(typeIdx);

      // Bina yüksekliği — level'a göre ölçekle
      final levelScale = math.min(totalLevel / 100, 1.0);
      final baseH = minBuildingH + rng.nextDouble() * (maxBuildingH - minBuildingH);
      final h = baseH * (0.5 + levelScale * 0.5);

      // Hafif sallanma
      final sway = math.sin(animProgress * math.pi * 2 + i * 0.7) * 1.5;

      final x = i * bWidth;
      final w = bWidth - 2;
      final top = groundY - h + sway;

      // Ana bina gövdesi
      final buildingPaint = Paint()
        ..shader = LinearGradient(
          colors: [grad[0].withValues(alpha: 0.9), grad[1].withValues(alpha: 0.7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(x, top, w, h));

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, top, w, h),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        buildingPaint,
      );

      // Pencereler
      _drawWindows(canvas, x + 2, top + 8, w - 4, h - 16, grad[1], rng);

      // Çatı anten
      if (typeIdx >= 7) {
        final antP = Paint()..color = grad[1].withValues(alpha: 0.8)..strokeWidth = 1.5..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(x + w / 2, top), Offset(x + w / 2, top - 12 - sway * 2), antP);
        canvas.drawCircle(Offset(x + w / 2, top - 13), 2, Paint()..color = AppColors.danger);
      }
    }
  }

  void _drawWindows(Canvas canvas, double bx, double by, double bw, double bh, Color color, math.Random rng) {
    const cols = 3;
    final rows = math.max((bh / 14).floor(), 2);
    final ww = (bw - 6) / cols;
    final wh = 8.0;
    final winPaint = Paint()..color = color.withValues(alpha: 0.4 + rng.nextDouble() * 0.3);
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (rng.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(bx + 3 + c * ww, by + 4 + r * 14.0, ww - 3, wh),
            winPaint..color = color.withValues(alpha: rng.nextBool() ? 0.6 : 0.2),
          );
        }
      }
    }
  }

  void _drawDefaultSkyline(Canvas canvas, Size size) {
    final groundY = size.height * 0.9;
    final paint = Paint()..color = const Color(0xFF1A3252).withValues(alpha: 0.6);
    final heights = [60.0, 90.0, 50.0, 110.0, 70.0, 40.0, 80.0];
    final w = size.width / heights.length;
    for (int i = 0; i < heights.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(i * w + 1, groundY - heights[i], w - 2, heights[i]),
          topLeft: const Radius.circular(3), topRight: const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  void _drawGround(Canvas canvas, Size size) {
    final groundY = size.height * 0.91;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFF0A1A2E), const Color(0xFF051020)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, groundY, size.width, size.height - groundY));
    canvas.drawRect(Rect.fromLTWH(0, groundY, size.width, size.height - groundY), paint);

    // Yol ışıkları
    final dotPaint = Paint()..color = AppColors.gold.withValues(alpha: 0.5);
    for (double x = 10; x < size.width; x += 30) {
      canvas.drawCircle(Offset(x, groundY + 4), 1.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(CitySkylinePainter old) =>
      old.animProgress != animProgress ||
      old.totalLevel != totalLevel ||
      old.propertyTypeIndices.length != propertyTypeIndices.length;
}
