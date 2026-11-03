import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/event_model.dart';

class EventCard extends StatelessWidget {
  final GameEvent event;
  final int countdown;
  final VoidCallback onOptionA;
  final VoidCallback onOptionB;

  const EventCard({
    super.key,
    required this.event,
    required this.countdown,
    required this.onOptionA,
    required this.onOptionB,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (countdown / event.timerSec).clamp(0.0, 1.0);
    final timerColor = pct > 0.5
        ? AppColors.success
        : pct > 0.25
            ? AppColors.warning
            : AppColors.danger;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            event.severityColor.withValues(alpha: 0.12),
            AppColors.bgCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: event.severityColor.withValues(alpha: 0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: event.severityColor.withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Başlık bandı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: event.severityColor.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Text(event.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.severityLabel,
                        style: TextStyle(
                          color: event.severityColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        event.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ],
                  ),
                ),
                // Geri sayım
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.bgMedium,
                    border: Border.all(color: timerColor, width: 2.5),
                  ),
                  child: Center(
                    child: Text(
                      '$countdown',
                      style: TextStyle(
                        color: timerColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Nunito',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Timer bar
          ClipRRect(
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.bgMedium,
              valueColor: AlwaysStoppedAnimation(timerColor),
              minHeight: 3,
            ),
          ),
          // Açıklama
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              event.description,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          // Butonlar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: _OptionButton(
                    label: event.optionALabel,
                    outcome: event.optionAOutcome,
                    onTap: onOptionA,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _OptionButton(
                    label: event.optionBLabel,
                    outcome: event.optionBOutcome,
                    onTap: onOptionB,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: -0.3, duration: 400.ms, curve: Curves.easeOut)
        .fadeIn(duration: 300.ms);
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final EventOutcome outcome;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.outcome,
    required this.onTap,
  });

  Color get _color {
    switch (outcome) {
      case EventOutcome.positive: return AppColors.success;
      case EventOutcome.negative: return AppColors.danger;
      case EventOutcome.neutral:  return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_color.withValues(alpha: 0.15), _color.withValues(alpha: 0.08)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _color.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            height: 1.4,
            fontFamily: 'Nunito',
          ),
        ),
      ),
    );
  }
}
