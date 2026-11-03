import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class CityConfig {
  final int          index;
  final String       name;
  final String       emoji;
  final List<Color>  gradient;
  final double       unlockCash;     // 0 = baştan açık
  final int          prestigeRequired;
  final String       specialEvent;
  final String       description;

  const CityConfig({
    required this.index,
    required this.name,
    required this.emoji,
    required this.gradient,
    this.unlockCash = 0,
    this.prestigeRequired = 0,
    required this.specialEvent,
    required this.description,
  });

  bool canUnlock(double totalEarned, int prestigeCount) =>
      totalEarned >= unlockCash && prestigeCount >= prestigeRequired;
}

const List<CityConfig> kCities = [
  CityConfig(index:  0, name: 'İstanbul',  emoji: '🌉', gradient: AppColors.istanbul,  unlockCash:  0,               specialEvent: 'Boğaz Köprüsü Projesi',    description: 'Türkiye\'nin kalbi, fırsatlar ve riskler bir arada'),
  CityConfig(index:  1, name: 'Ankara',    emoji: '🏛️', gradient: AppColors.ankara,    unlockCash:  500000,          specialEvent: 'Devlet İhalesi',           description: 'Başkent mülkleri istikrarlı ama sıkıcı'),
  CityConfig(index:  2, name: 'İzmir',     emoji: '⛵', gradient: AppColors.izmir,     unlockCash:  5000000,         specialEvent: 'Liman Anlaşması',          description: 'Ege\'nin incisi, turizm cenneti'),
  CityConfig(index:  3, name: 'Antalya',   emoji: '🌊', gradient: AppColors.antalya,   unlockCash:  50000000,        specialEvent: 'Turizm Patlaması',         description: 'Otel gelirleri tavan yaparken riskler de büyür'),
  CityConfig(index:  4, name: 'Bursa',     emoji: '🏔️', gradient: AppColors.bursa,     unlockCash:  500000000,       specialEvent: 'Fabrika Yatırımı',         description: 'Sanayi şehri, düzenli ve güvenilir'),
  CityConfig(index:  5, name: 'Trabzon',   emoji: '🌿', gradient: AppColors.trabzon,   unlockCash:  5000000000,      specialEvent: 'Karadeniz Projesi',        description: 'Sessiz ama büyük fırsatlar saklı'),
  CityConfig(index:  6, name: 'Gaziantep', emoji: '🌶️', gradient: AppColors.gaziantep, unlockCash:  50000000000,     specialEvent: 'Sanayi Bölgesi',           description: 'Anadolu\'nun yükselen yıldızı'),
  CityConfig(index:  7, name: 'Dubai',     emoji: '🌇', gradient: AppColors.dubai,     unlockCash:  500000000000,    specialEvent: 'Offshore Fırsatı',         description: 'Gökyüzü sınır, vergi yok!'),
  CityConfig(index:  8, name: 'Londra',    emoji: '🎡', gradient: AppColors.londra,    unlockCash:  5000000000000,   specialEvent: 'Brexit Fırsatı',           description: 'Tarihi ve prestijli, riskleri de tarihi'),
  CityConfig(index:  9, name: 'Paris',     emoji: '🗼', gradient: AppColors.paris,     unlockCash:  50000000000000,  specialEvent: 'Lüks Mülk Teklifi',        description: 'Aşk şehri, lüks mülkler'),
  CityConfig(index: 10, name: 'New York',  emoji: '🗽', gradient: AppColors.newYork,   unlockCash:  500000000000000, specialEvent: 'Wall Street Krizi',         description: 'Hiç uyumayan şehir, her an değişir'),
  CityConfig(index: 11, name: 'Tokyo',     emoji: '🌸', gradient: AppColors.tokyo,     unlockCash:  5e15,            specialEvent: 'Teknoloji Parkı',          description: 'Fütüristik şehir, teknoloji yatırımları'),
  CityConfig(index: 12, name: 'Singapur',  emoji: '💎', gradient: AppColors.singapur,  unlockCash:  5e16,            specialEvent: 'Vergi Cenneti',            description: 'Küçük ada, devasa servetler'),
  CityConfig(index: 13, name: 'Sydney',    emoji: '🦘', gradient: AppColors.sydney,    unlockCash:  5e17,            specialEvent: 'Sahil Projesi',            description: 'Güneş, deniz ve para'),
  CityConfig(index: 14, name: 'Hong Kong', emoji: '🐉', gradient: AppColors.hongKong,  unlockCash:  5e18,            specialEvent: 'Finans Merkezi',           description: 'Asya\'nın finans kalbi'),
  CityConfig(index: 15, name: 'Monaco',    emoji: '👑', gradient: AppColors.monaco,    unlockCash:  5e19,            specialEvent: 'Milyarder Yatırımcı',      description: 'Sadece milyarderler burada oynuyor'),
  CityConfig(index: 16, name: 'Zürih',     emoji: '⛷️', gradient: AppColors.zurich,    unlockCash:  5e20,            specialEvent: 'İsviçre Bankası',          description: 'Para koruluğunun başkenti'),
  CityConfig(index: 17, name: 'Moskova',   emoji: '❄️', gradient: AppColors.moskova,   unlockCash:  5e21,            specialEvent: 'Devlet Ortaklığı',         description: 'Riskli ama kazanç muazzam'),
  CityConfig(index: 18, name: 'Las Vegas', emoji: '🎰', gradient: AppColors.lasVegas,  unlockCash:  5e22,            specialEvent: 'Casino Kompleksi',         description: 'Kumar gibi — yüksek risk, yüksek getiri'),
  CityConfig(index: 19, name: 'Ay Üssü',   emoji: '🌕', gradient: AppColors.ayUssu,    unlockCash:  0,               prestigeRequired: 5, specialEvent: 'Uzay Turizmi', description: 'En büyük imparatorluklar burada son bulur'),
];
