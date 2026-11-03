import 'package:flutter/material.dart';
import '../models/property_model.dart';

const List<PropertyType> kPropertyTypes = [
  PropertyType(
    index: 0, name: 'Müstakil Ev', emoji: '🏠',
    color: Color(0xFF8D6E63), colorDark: Color(0xFF4E342E),
    basePrice: 500, baseIncomePerSec: 1,
  ),
  PropertyType(
    index: 1, name: 'Kiralık Daire', emoji: '🏢',
    color: Color(0xFF1E88E5), colorDark: Color(0xFF0D47A1),
    basePrice: 2000, baseIncomePerSec: 5,
  ),
  PropertyType(
    index: 2, name: 'Apartman', emoji: '🏗️',
    color: Color(0xFFFDD835), colorDark: Color(0xFFF57F17),
    basePrice: 8000, baseIncomePerSec: 18,
  ),
  PropertyType(
    index: 3, name: 'Butik Otel', emoji: '🏨',
    color: Color(0xFFAB47BC), colorDark: Color(0xFF4A148C),
    basePrice: 30000, baseIncomePerSec: 70,
  ),
  PropertyType(
    index: 4, name: 'Alışveriş Merkezi', emoji: '🛒',
    color: Color(0xFFEF5350), colorDark: Color(0xFFB71C1C),
    basePrice: 100000, baseIncomePerSec: 250,
  ),
  PropertyType(
    index: 5, name: 'Lüks Villa', emoji: '🏡',
    color: Color(0xFFFF7043), colorDark: Color(0xFFBF360C),
    basePrice: 400000, baseIncomePerSec: 900,
  ),
  PropertyType(
    index: 6, name: 'Rezidans', emoji: '🌆',
    color: Color(0xFF26C6DA), colorDark: Color(0xFF006064),
    basePrice: 1500000, baseIncomePerSec: 3500,
  ),
  PropertyType(
    index: 7, name: 'Plaza', emoji: '🏛️',
    color: Color(0xFF66BB6A), colorDark: Color(0xFF1B5E20),
    basePrice: 6000000, baseIncomePerSec: 14000,
  ),
  PropertyType(
    index: 8, name: '5 Yıldızlı Otel', emoji: '⭐',
    color: Color(0xFFFFD700), colorDark: Color(0xFFB8860B),
    basePrice: 25000000, baseIncomePerSec: 60000,
  ),
  PropertyType(
    index: 9, name: 'Gökdelen', emoji: '🚀',
    color: Color(0xFF80DEEA), colorDark: Color(0xFF00BCD4),
    basePrice: 100000000, baseIncomePerSec: 250000,
  ),
  PropertyType(
    index: 10, name: 'Süper Mall', emoji: '🌟',
    color: Color(0xFFF06292), colorDark: Color(0xFFAD1457),
    basePrice: 500000000, baseIncomePerSec: 1200000,
  ),
  PropertyType(
    index: 11, name: 'Mega Kule', emoji: '👑',
    color: Color(0xFFFFD700), colorDark: Color(0xFF6D4C41),
    basePrice: 2000000000, baseIncomePerSec: 5000000,
  ),
];

const List<TenantConfig> kTenantConfigs = [
  TenantConfig(type: TenantType.ogrenci,   label: 'Öğrenci',    emoji: '🎓', rentMultiplier: 0.7, damageRisk: 0.3, complaintRate: 0.8, description: 'Ucuz ama bakım masrafı yüksek'),
  TenantConfig(type: TenantType.aile,      label: 'Aile',       emoji: '👨‍👩‍👧', rentMultiplier: 1.0, damageRisk: 0.05, complaintRate: 0.4, description: 'Standart, güvenilir kiracı'),
  TenantConfig(type: TenantType.gencCift,  label: 'Genç Çift',  emoji: '💑', rentMultiplier: 0.9, damageRisk: 0.02, complaintRate: 0.2, description: 'Sakin, ödeme düzenli'),
  TenantConfig(type: TenantType.yabanci,   label: 'Yabancı',    emoji: '🌍', rentMultiplier: 1.4, damageRisk: 0.02, complaintRate: 0.1, description: 'Dövizle öder, çok az şikayet'),
  TenantConfig(type: TenantType.ceo,       label: 'CEO',        emoji: '💼', rentMultiplier: 2.0, damageRisk: 0.0,  complaintRate: 0.9, description: 'Yüksek kira, lüks talep'),
  TenantConfig(type: TenantType.sanatci,   label: 'Sanatçı',    emoji: '🎨', rentMultiplier: 0.8, damageRisk: 0.5, complaintRate: 0.5, description: 'Ödeme gecikmeli, hasar riski'),
  TenantConfig(type: TenantType.turist,    label: 'Turist',     emoji: '🏖️', rentMultiplier: 1.8, damageRisk: 0.1, complaintRate: 0.6, description: 'Kısa süreli, yüksek gelir'),
  TenantConfig(type: TenantType.sirket,    label: 'Şirket',     emoji: '🏢', rentMultiplier: 3.0, damageRisk: 0.0,  complaintRate: 0.0, description: 'Yıllık kontrat, garanti gelir'),
];
