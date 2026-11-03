import 'package:flutter/material.dart';
import '../../core/constants/game_constants.dart';

enum TenantType { ogrenci, aile, gencCift, yabanci, ceo, sanatci, turist, sirket }

class TenantConfig {
  final TenantType type;
  final String label;
  final String emoji;
  final double rentMultiplier;
  final double damageRisk;
  final double complaintRate;
  final String description;

  const TenantConfig({
    required this.type,
    required this.label,
    required this.emoji,
    required this.rentMultiplier,
    required this.damageRisk,
    required this.complaintRate,
    required this.description,
  });
}

class PropertyState {
  final String id;
  final int    typeIndex;
  int          level;
  bool         hasManager;
  double       incomeTimer;   // 0..1 — ne zaman tick dolacak
  TenantType?  tenantType;
  int          tenantSatisfaction;
  bool         isEmpty;       // kiracı yok → sadece gider

  PropertyState({
    required this.id,
    required this.typeIndex,
    this.level = 1,
    this.hasManager = false,
    this.incomeTimer = 0,
    this.tenantType,
    this.tenantSatisfaction = 80,
    this.isEmpty = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'typeIndex': typeIndex,
    'level': level,
    'hasManager': hasManager,
    'tenantType': tenantType?.index,
    'tenantSatisfaction': tenantSatisfaction,
    'isEmpty': isEmpty,
  };

  factory PropertyState.fromJson(Map<String, dynamic> j) => PropertyState(
    id: j['id'],
    typeIndex: j['typeIndex'],
    level: j['level'] ?? 1,
    hasManager: j['hasManager'] ?? false,
    tenantType: j['tenantType'] != null ? TenantType.values[j['tenantType']] : null,
    tenantSatisfaction: j['tenantSatisfaction'] ?? 80,
    isEmpty: j['isEmpty'] ?? false,
  );
}

/// İmmutable mülk tipi tanımı
class PropertyType {
  final int    index;
  final String name;
  final String emoji;
  final Color  color;
  final Color  colorDark;
  final double basePrice;
  final double baseIncomePerSec;

  const PropertyType({
    required this.index,
    required this.name,
    required this.emoji,
    required this.color,
    required this.colorDark,
    required this.basePrice,
    required this.baseIncomePerSec,
  });

  // Seviye bazlı fiyat
  double priceAtLevel(int level) =>
      basePrice * _levelMultiplier(level) * GameConstants.levelCostMultiplier;

  // Mevcut seviye geliri (milestone bonusları dahil)
  double incomeAtLevel(int level) {
    double mult = _levelMultiplier(level);
    // milestone bonus
    for (final entry in GameConstants.levelBonuses.entries) {
      if (level >= entry.key) mult *= entry.value;
    }
    return baseIncomePerSec * mult;
  }

  double _levelMultiplier(int level) => level.toDouble();

  double managerCost(int level) =>
      priceAtLevel(level) * GameConstants.managerCostMultiplier;
}
