import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// 12 farklı bina tipini CustomPainter ile çizen widget
class BuildingPainter extends CustomPainter {
  final int typeIndex;
  final Color color;
  final Color colorDark;
  final double animValue; // 0..1 idle animasyon

  const BuildingPainter({
    required this.typeIndex,
    required this.color,
    required this.colorDark,
    this.animValue = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    switch (typeIndex) {
      case 0: _drawHouse(canvas, w, h);       break;
      case 1: _drawApartment(canvas, w, h);   break;
      case 2: _drawBlock(canvas, w, h);       break;
      case 3: _drawHotel(canvas, w, h);       break;
      case 4: _drawMall(canvas, w, h);        break;
      case 5: _drawVilla(canvas, w, h);       break;
      case 6: _drawResidence(canvas, w, h);   break;
      case 7: _drawPlaza(canvas, w, h);       break;
      case 8: _drawLuxuryHotel(canvas, w, h); break;
      case 9: _drawSkyscraper(canvas, w, h);  break;
      case 10: _drawSuperMall(canvas, w, h);  break;
      case 11: _drawMegaTower(canvas, w, h);  break;
      default: _drawHouse(canvas, w, h);
    }
  }

  Paint _fill(Color c) => Paint()..color = c..style = PaintingStyle.fill;
  Paint _stroke(Color c, double w) => Paint()..color = c..style = PaintingStyle.stroke..strokeWidth = w;

  void _drawHouse(Canvas c, double w, double h) {
    // Gövde
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.1, h*0.45, w*0.8, h*0.5), const Radius.circular(4)), _fill(color));
    // Çatı
    final roof = Path()..moveTo(w*0.05, h*0.47)..lineTo(w*0.5, h*0.1)..lineTo(w*0.95, h*0.47)..close();
    c.drawPath(roof, _fill(colorDark));
    // Kapı
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.38, h*0.65, w*0.24, h*0.3), const Radius.circular(3)), _fill(colorDark));
    // Pencere ×2
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.14, h*0.55, w*0.22, h*0.18), const Radius.circular(3)), _fill(AppColors.gold.withValues(alpha: 0.8)));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.64, h*0.55, w*0.22, h*0.18), const Radius.circular(3)), _fill(AppColors.gold.withValues(alpha: 0.8)));
  }

  void _drawApartment(Canvas c, double w, double h) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.15, h*0.2, w*0.7, h*0.76), const Radius.circular(6)), _fill(color));
    // Üst kısım
    c.drawRect(Rect.fromLTWH(w*0.25, h*0.1, w*0.5, h*0.12), _fill(colorDark));
    // Pencere ızgarası 3×4
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 3; col++) {
        final wx = w*0.22 + col * w*0.22;
        final wy = h*0.25 + row * h*0.16;
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(wx, wy, w*0.16, h*0.1), const Radius.circular(2)),
            _fill(AppColors.gold.withValues(alpha: row < 2 ? 0.9 : 0.4)));
      }
    }
  }

  void _drawBlock(Canvas c, double w, double h) {
    // Ana blok
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.08, h*0.15, w*0.84, h*0.81), const Radius.circular(8)), _fill(color));
    // Üst çizgi
    c.drawRect(Rect.fromLTWH(w*0.08, h*0.15, w*0.84, h*0.08), _fill(colorDark));
    // Yatay bölüm çizgileri
    for (int i = 1; i < 4; i++) {
      c.drawLine(Offset(w*0.08, h*(0.23 + i*0.18)), Offset(w*0.92, h*(0.23 + i*0.18)),
          _stroke(colorDark.withValues(alpha: 0.5), 1));
    }
    // Pencere ızgarası
    for (int r = 0; r < 4; r++) {
      for (int col = 0; col < 4; col++) {
        c.drawRect(Rect.fromLTWH(w*0.16 + col*w*0.19, h*0.27 + r*h*0.18, w*0.12, h*0.1),
            _fill(AppColors.gold.withValues(alpha: 0.7)));
      }
    }
  }

  void _drawHotel(Canvas c, double w, double h) {
    // Zemin
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.05, h*0.55, w*0.9, h*0.41), const Radius.circular(4)), _fill(color));
    // Kule
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.25, h*0.2, w*0.5, h*0.4), const Radius.circular(6)), _fill(colorDark));
    // Tepe
    c.drawCircle(Offset(w*0.5, h*0.18), w*0.08, _fill(AppColors.gold));
    // Pencereler
    for (int r = 0; r < 3; r++) {
      for (int col = 0; col < 3; col++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.12 + col*w*0.28, h*0.6 + r*h*0.1, w*0.18, h*0.07), const Radius.circular(2)),
            _fill(AppColors.goldLight.withValues(alpha: 0.8)));
      }
    }
  }

  void _drawMall(Canvas c, double w, double h) {
    // Ana yapı — yatay geniş
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.02, h*0.35, w*0.96, h*0.61), const Radius.circular(8)), _fill(color));
    // Kubbe çatı
    final dome = Path()..addArc(Rect.fromLTWH(w*0.15, h*0.1, w*0.7, h*0.35), 0, -3.14159);
    c.drawPath(dome, _fill(colorDark));
    // Büyük cam
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.3, h*0.38, w*0.4, h*0.3), const Radius.circular(4)),
        _fill(AppColors.info.withValues(alpha: 0.4)));
    // Taraflar küçük pencere
    for (int i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH(w*0.05 + i*w*0.05, h*0.45, w*0.04, h*0.12), _fill(AppColors.goldLight.withValues(alpha: 0.6)));
      c.drawRect(Rect.fromLTWH(w*0.76 + i*w*0.05, h*0.45, w*0.04, h*0.12), _fill(AppColors.goldLight.withValues(alpha: 0.6)));
    }
  }

  void _drawVilla(Canvas c, double w, double h) {
    // Ana bina 2 katlı
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.08, h*0.4, w*0.84, h*0.56), const Radius.circular(6)), _fill(color));
    // Üst kat daha küçük
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.2, h*0.2, w*0.6, h*0.25), const Radius.circular(6)), _fill(colorDark));
    // Geniş çatı
    final roof = Path()..moveTo(w*0.0, h*0.22)..lineTo(w*0.5, h*0.04)..lineTo(w*1.0, h*0.22)..close();
    c.drawPath(roof, _fill(colorDark.withValues(alpha: 0.7)));
    // Sütunlar
    for (int i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH(w*0.15 + i*w*0.28, h*0.58, w*0.06, h*0.38), _fill(AppColors.gold.withValues(alpha: 0.6)));
    }
    // Kapı
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.38, h*0.66, w*0.24, h*0.3), const Radius.circular(4)), _fill(colorDark));
  }

  void _drawResidence(Canvas c, double w, double h) {
    // İnce yüksek bina
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.2, h*0.05, w*0.6, h*0.9), const Radius.circular(10)), _fill(color));
    // Cam doku
    for (int r = 0; r < 8; r++) {
      for (int col = 0; col < 2; col++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.27 + col*w*0.24, h*0.1 + r*h*0.1, w*0.18, h*0.07), const Radius.circular(2)),
            _fill(AppColors.info.withValues(alpha: r.isEven ? 0.7 : 0.3)));
      }
    }
    // Tepe spot
    c.drawCircle(Offset(w*0.5, h*0.04), w*0.05, _fill(AppColors.gold));
  }

  void _drawPlaza(Canvas c, double w, double h) {
    // Geniş kule
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.1, h*0.08, w*0.8, h*0.88), const Radius.circular(12)), _fill(color));
    // Cam cephe renk şeridi
    c.drawRect(Rect.fromLTWH(w*0.1, h*0.08, w*0.15, h*0.88), _fill(colorDark.withValues(alpha: 0.5)));
    c.drawRect(Rect.fromLTWH(w*0.75, h*0.08, w*0.15, h*0.88), _fill(colorDark.withValues(alpha: 0.5)));
    // Kat çizgileri
    for (int i = 1; i < 8; i++) {
      c.drawLine(Offset(w*0.1, h*(0.08 + i*0.11)), Offset(w*0.9, h*(0.08 + i*0.11)),
          _stroke(Colors.white.withValues(alpha: 0.15), 1.5));
    }
    // Tepede logo alanı
    c.drawRect(Rect.fromLTWH(w*0.3, h*0.08, w*0.4, h*0.06), _fill(AppColors.gold.withValues(alpha: 0.8)));
  }

  void _drawLuxuryHotel(Canvas c, double w, double h) {
    // 2 yan kule + orta
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.0, h*0.3, w*0.28, h*0.66), const Radius.circular(6)), _fill(colorDark));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.72, h*0.3, w*0.28, h*0.66), const Radius.circular(6)), _fill(colorDark));
    // Orta ana bina
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.2, h*0.05, w*0.6, h*0.91), const Radius.circular(10)), _fill(color));
    // Altın çerçeve
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.2, h*0.05, w*0.6, h*0.91), const Radius.circular(10)),
        _stroke(AppColors.gold.withValues(alpha: 0.6), 2));
    // Yıldızlar üstte
    for (int i = 0; i < 5; i++) {
      c.drawCircle(Offset(w*0.28 + i*w*0.12, h*0.1), w*0.04, _fill(AppColors.gold));
    }
    // Pencere ızgarası
    for (int r = 0; r < 5; r++) {
      for (int col = 0; col < 3; col++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.26 + col*w*0.18, h*0.18 + r*h*0.14, w*0.13, h*0.09), const Radius.circular(2)),
            _fill(AppColors.goldLight.withValues(alpha: 0.9)));
      }
    }
  }

  void _drawSkyscraper(Canvas c, double w, double h) {
    // Kademeli kule
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.05, h*0.6, w*0.9, h*0.36), const Radius.circular(4)), _fill(color));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.15, h*0.35, w*0.7, h*0.3), const Radius.circular(6)), _fill(color));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.28, h*0.12, w*0.44, h*0.27), const Radius.circular(8)), _fill(colorDark));
    // İğne tepe
    c.drawPath(Path()..moveTo(w*0.5, h*0.0)..lineTo(w*0.44, h*0.14)..lineTo(w*0.56, h*0.14)..close(),
        _fill(AppColors.gold));
    // Cam yüzey
    c.drawRect(Rect.fromLTWH(w*0.08, h*0.62, w*0.84, h*0.32), _fill(AppColors.info.withValues(alpha: 0.12)));
    // Pencere satırları
    for (int r = 0; r < 6; r++) {
      c.drawLine(Offset(w*0.05, h*0.625 + r*h*0.054), Offset(w*0.95, h*0.625 + r*h*0.054),
          _stroke(AppColors.goldLight.withValues(alpha: 0.25), 1));
    }
  }

  void _drawSuperMall(Canvas c, double w, double h) {
    // Kompleks yapı — çoklu bina
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.0, h*0.45, w*1.0, h*0.51), const Radius.circular(8)), _fill(color));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.1, h*0.25, w*0.35, h*0.4), const Radius.circular(6)), _fill(colorDark));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.55, h*0.18, w*0.35, h*0.47), const Radius.circular(6)), _fill(colorDark));
    // Köprü
    c.drawRect(Rect.fromLTWH(w*0.38, h*0.32, w*0.24, h*0.06), _fill(AppColors.gold.withValues(alpha: 0.7)));
    // Neon çizgiler
    for (int i = 0; i < 4; i++) {
      c.drawLine(Offset(w*0.0, h*0.47 + i*h*0.13), Offset(w*1.0, h*0.47 + i*h*0.13),
          _stroke(color.withValues(alpha: 0.3), 1.5));
    }
  }

  void _drawMegaTower(Canvas c, double w, double h) {
    // Mega kule — helisel/spiral
    // Zemin geniş
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.0, h*0.7, w*1.0, h*0.26), const Radius.circular(6)), _fill(colorDark));
    // Orta gövde
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.15, h*0.3, w*0.7, h*0.45), const Radius.circular(12)), _fill(color));
    // Üst daralma
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w*0.3, h*0.06, w*0.4, h*0.28), const Radius.circular(16)), _fill(colorDark));
    // Crown
    c.drawCircle(Offset(w*0.5, h*0.04), w*0.12, _fill(AppColors.gold));
    c.drawCircle(Offset(w*0.5, h*0.04), w*0.07, _fill(Colors.white));
    // Spiral doku
    final paint = _stroke(AppColors.gold.withValues(alpha: 0.4), 2);
    for (int i = 0; i < 4; i++) {
      c.drawArc(Rect.fromLTWH(w*0.15, h*0.3 + i*h*0.1, w*0.7, h*0.1), 0, 3.14, false, paint);
    }
    // Alt logo ışık
    c.drawRect(Rect.fromLTWH(w*0.3, h*0.72, w*0.4, h*0.04), _fill(AppColors.gold.withValues(alpha: 0.8)));
  }

  @override
  bool shouldRepaint(BuildingPainter old) =>
      old.typeIndex != typeIndex || old.animValue != animValue;
}
