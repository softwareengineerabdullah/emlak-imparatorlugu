import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/number_formatter.dart';
import '../../data/repositories/game_repository.dart';

class BankruptcyScreen extends StatefulWidget {
  const BankruptcyScreen({super.key});

  @override
  State<BankruptcyScreen> createState() => _BankruptcyScreenState();
}

class _BankruptcyScreenState extends State<BankruptcyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: 600.ms)..repeat(count: 3);
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() { _shakeCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final state = repo.state;

    return Scaffold(
      backgroundColor: AppColors.bankruptcy,
      body: AnimatedBuilder(
        animation: _shakeCtrl,
        builder: (_, child) => Transform.translate(
          offset: Offset(_shakeCtrl.isAnimating ? (_shakeCtrl.value * 2 - 1) * 8 : 0, 0),
          child: child,
        ),
        child: Stack(
          children: [
            // Kırmızı arka plan overlay
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [Color(0xFF3E0000), AppColors.bankruptcy],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // İflas simgesi
                    const Text('💥', style: TextStyle(fontSize: 80))
                        .animate().scale(begin: const Offset(0, 0), duration: 600.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 24),
                    // Başlık
                    const Text(
                      'İFLAS!',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Nunito',
                        letterSpacing: 4,
                        shadows: [Shadow(color: Color(0xFFFF1744), blurRadius: 20)],
                      ),
                    ).animate(delay: 200.ms).fadeIn().shimmer(color: AppColors.danger),
                    const SizedBox(height: 12),
                    Text(
                      'Nakit: ${NumberFormatter.format(state.cash)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w700),
                    ).animate(delay: 300.ms).fadeIn(),
                    const SizedBox(height: 8),
                    Text(
                      'Sen de bunu yaşadın. Ama hikaye bitmedi...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ).animate(delay: 400.ms).fadeIn(),
                    const SizedBox(height: 48),
                    // Seçenekler
                    ...[
                      _BankruptOption(
                        emoji: '📺',
                        title: 'Reklam İzle → Kurtarıl',
                        subtitle: '5.000₺ nakit kurtarma',
                        color: AppColors.success,
                        delay: 500,
                        onTap: () {
                          repo.rescueFromBankruptcy();
                          Navigator.of(context).pop();
                        },
                      ),
                      _BankruptOption(
                        emoji: '🏠',
                        title: 'Mülk Sat',
                        subtitle: 'En değerli mülkü %45 fiyatına sat',
                        color: AppColors.warning,
                        delay: 600,
                        onTap: () {
                          final props = repo.currentProperties;
                          if (props.isNotEmpty) {
                            repo.sellProperty(
                              state.currentCityIndex,
                              props.last.id,
                              bankruptcy: true,
                            );
                          }
                          Navigator.of(context).pop();
                        },
                      ),
                      _BankruptOption(
                        emoji: '👑',
                        title: 'Prestij Yap',
                        subtitle: 'Sıfırla, ama kalıcı çarpanla geri dön',
                        color: AppColors.prestigePurple,
                        delay: 700,
                        onTap: () {
                          repo.prestige();
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                      ),
                      _BankruptOption(
                        emoji: '🔄',
                        title: 'Sıfırdan Başla',
                        subtitle: 'Her şeyi sil, yeniden başla',
                        color: AppColors.textMuted,
                        delay: 800,
                        onTap: () => _confirmReset(context, repo),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'İflas #${state.totalBankruptcies + 1}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ).animate(delay: 900.ms).fadeIn(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, GameRepository repo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Emin misin?', style: TextStyle(color: AppColors.textPrimary, fontFamily: 'Nunito')),
        content: const Text('Tüm ilerleme silinecek.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              // Prestige without multiplier = basically reset
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Sıfırla', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _BankruptOption extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _BankruptOption({
    required this.emoji, required this.title, required this.subtitle,
    required this.color, required this.delay, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () { HapticFeedback.mediumImpact(); onTap(); },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Nunito')),
                    Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.6), size: 16),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: delay)).slideX(begin: 0.2, duration: 300.ms).fadeIn();
  }
}
