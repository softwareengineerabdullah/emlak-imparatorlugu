import 'package:flutter/material.dart';

/// Tolak Studio — Emlak İmparatorluğu premium renk sistemi
class AppColors {
  AppColors._();

  // ── Arka plan (derin, dramatik) ──────────────────────────────────────────
  static const Color bg0 = Color(0xFF040D1A);   // en derin
  static const Color bg1 = Color(0xFF071525);   // sayfa bg
  static const Color bg2 = Color(0xFF0C1E33);   // kart alt katman
  static const Color bg3 = Color(0xFF112440);   // kart yüzey
  static const Color bg4 = Color(0xFF17305A);   // seçili/hover

  // ── Altın sistemi ────────────────────────────────────────────────────────
  static const Color gold      = Color(0xFFFFCC00);
  static const Color goldLight = Color(0xFFFFF3B0);
  static const Color goldDark  = Color(0xFFCC9900);
  static const Color goldGlow  = Color(0x55FFCC00);

  // ── Aksan ────────────────────────────────────────────────────────────────
  static const Color accent    = Color(0xFFFF7A00);
  static const Color accentGlow = Color(0x44FF7A00);

  // ── Durum renkleri ───────────────────────────────────────────────────────
  static const Color success   = Color(0xFF00E676);
  static const Color successBg = Color(0xFF00251A);
  static const Color warning   = Color(0xFFFFAB40);
  static const Color warningBg = Color(0xFF2A1500);
  static const Color danger    = Color(0xFFFF3D57);
  static const Color dangerBg  = Color(0xFF2D0010);
  static const Color info      = Color(0xFF40C4FF);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF0F4FF);
  static const Color textSecondary = Color(0xFF8899B0);
  static const Color textMuted     = Color(0xFF445566);
  static const Color textGold      = Color(0xFFFFCC00);

  // ── Kenarlık ─────────────────────────────────────────────────────────────
  static const Color border0 = Color(0x10FFFFFF);
  static const Color border1 = Color(0x20FFFFFF);
  static const Color borderGold = Color(0x50FFCC00);

  // ── Mülk tip renkleri (her mülkün kendi kimliği) ─────────────────────────
  static const List<List<Color>> propertyGradients = [
    [Color(0xFF8B5E3C), Color(0xFFD4956A)],  // 0 Müstakil — toprak
    [Color(0xFF1565C0), Color(0xFF42A5F5)],  // 1 Kiralık — mavi
    [Color(0xFF4E342E), Color(0xFFBCAAA4)],  // 2 Apartman — beton
    [Color(0xFF6A1B9A), Color(0xFFCE93D8)],  // 3 Butik Otel — mor
    [Color(0xFFC62828), Color(0xFFFF7043)],  // 4 AVM — kırmızı
    [Color(0xFF33691E), Color(0xFFAED581)],  // 5 Villa — yeşil
    [Color(0xFF006064), Color(0xFF4DD0E1)],  // 6 Rezidans — teal
    [Color(0xFF1A237E), Color(0xFF7986CB)],  // 7 Plaza — lacivert
    [Color(0xFFB8860B), Color(0xFFFFD700)],  // 8 5★ Otel — altın
    [Color(0xFF0D47A1), Color(0xFF80DEEA)],  // 9 Gökdelen — elektrik
    [Color(0xFFAD1457), Color(0xFFF48FB1)],  // 10 Süper Mall — pembe
    [Color(0xFF4A148C), Color(0xFFFFD700)],  // 11 Mega Kule — kraliyet
  ];

  static List<Color> propertyGrad(int index) =>
      propertyGradients[index.clamp(0, propertyGradients.length - 1)];

  // ── Gradientler ──────────────────────────────────────────────────────────
  static const LinearGradient bgGrad = LinearGradient(
    colors: [bg0, bg1], begin: Alignment.topCenter, end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGrad = LinearGradient(
    colors: [Color(0xFFFFF176), Color(0xFFFFCC00), Color(0xFFFF8F00)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static LinearGradient cardGrad(List<Color> colors, {double opacity = 1}) =>
      LinearGradient(
        colors: [colors[0].withValues(alpha: opacity), colors[1].withValues(alpha: opacity)],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      );

  // ── Geriye dönük uyumluluk aliasları ─────────────────────────────────────
  static const Color bgDark    = bg1;
  static const Color bgMedium  = bg2;
  static const Color bgCard    = bg3;
  static const Color bgCardAlt = bg2;
  static const Color divider   = border1;
  static const Color borderGold_ = borderGold;
  static const Color bankruptcy   = Color(0xFF1A0000);
  static const Color dangerDim    = dangerBg;
  static const Color warningDim   = warningBg;
  static const Color prestigePurple = Color(0xFFCE93D8);

  // Şehir renkleri (eski isimler → propertyGradients'dan türetilmiş)
  static const List<Color> istanbul  = [Color(0xFF8E0000), Color(0xFFFF5252)];
  static const List<Color> ankara    = [Color(0xFF4527A0), Color(0xFF9575CD)];
  static const List<Color> izmir     = [Color(0xFF006064), Color(0xFF26C6DA)];
  static const List<Color> bursa     = [Color(0xFF33691E), Color(0xFF9CCC65)];
  static const List<Color> antalya   = [Color(0xFF0277BD), Color(0xFF29B6F6)];
  static const List<Color> dubai     = [Color(0xFFB8860B), Color(0xFFFFD700)];
  static const List<Color> london    = [Color(0xFF37474F), Color(0xFF90A4AE)];
  static const List<Color> paris     = [Color(0xFF880E4F), Color(0xFFF48FB1)];
  static const List<Color> berlin    = [Color(0xFF263238), Color(0xFF78909C)];
  static const List<Color> newYork   = [Color(0xFF1A237E), Color(0xFF7986CB)];
  static const List<Color> tokyo     = [Color(0xFF880E4F), Color(0xFFFF80AB)];
  static const List<Color> singapur  = [Color(0xFF004D40), Color(0xFF69F0AE)];
  static const List<Color> sydney    = [Color(0xFF006064), Color(0xFF80DEEA)];
  static const List<Color> hongKong  = [Color(0xFF4A148C), Color(0xFFCE93D8)];
  static const List<Color> monaco    = [Color(0xFFB8860B), Color(0xFFFFF176)];
  static const List<Color> zurich    = [Color(0xFF37474F), Color(0xFF80CBC4)];
  static const List<Color> moskova   = [Color(0xFF8B0000), Color(0xFFFF7043)];
  static const List<Color> lasVegas  = [Color(0xFFFF6F00), Color(0xFFFFD740)];
  static const List<Color> ayUssu    = [Color(0xFF0D47A1), Color(0xFF82B1FF)];
  static const List<Color> trabzon   = [Color(0xFF1B5E20), Color(0xFF81C784)];
  static const List<Color> gaziantep = [Color(0xFF7B3F00), Color(0xFFD4956A)];
  static const List<Color> londra    = [Color(0xFF37474F), Color(0xFF90A4AE)];
}
