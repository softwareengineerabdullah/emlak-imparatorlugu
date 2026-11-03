import 'package:flutter/material.dart';

enum EventSeverity { bonus, firsat, kritik }
enum EventOutcome  { positive, negative, neutral }

class GameEvent {
  final String       id;
  final String       title;
  final String       description;
  final String       emoji;
  final EventSeverity severity;
  final String       optionALabel;
  final String       optionBLabel;
  final String       optionAResult;
  final String       optionBResult;
  final EventOutcome optionAOutcome;
  final EventOutcome optionBOutcome;
  // Efekt fonksiyonları GameRepository'de tanımlı
  final int          timerSec;        // kaç sn süresi var

  const GameEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.severity,
    required this.optionALabel,
    required this.optionBLabel,
    required this.optionAResult,
    required this.optionBResult,
    required this.optionAOutcome,
    required this.optionBOutcome,
    this.timerSec = 30,
  });

  Color get severityColor {
    switch (severity) {
      case EventSeverity.bonus:   return const Color(0xFF00E676);
      case EventSeverity.firsat:  return const Color(0xFFFFAB40);
      case EventSeverity.kritik:  return const Color(0xFFFF1744);
    }
  }

  String get severityLabel {
    switch (severity) {
      case EventSeverity.bonus:   return '🟢 BONUS';
      case EventSeverity.firsat:  return '🟡 FIRSAT';
      case EventSeverity.kritik:  return '🔴 KRİTİK';
    }
  }
}
