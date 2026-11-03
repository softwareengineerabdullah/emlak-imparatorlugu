import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/number_formatter.dart';
import '../../data/repositories/game_repository.dart';
import '../../data/content/cities_data.dart';

class CityMapScreen extends StatelessWidget {
  const CityMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final state = repo.state;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.bgMedium,
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                '🌍 Şehir İmparatorluğu',
                style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 16),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF112240), AppColors.bgDark],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final city = kCities[i];
                  final isUnlocked = state.unlockedCities.contains(city.index);
                  final isActive = state.currentCityIndex == city.index;
                  final canUnlock = city.canUnlock(state.totalEarned, state.prestigeCount);
                  final propCount = (state.cityProperties[city.index] ?? []).length;

                  return _CityCard(
                    city: city,
                    isUnlocked: isUnlocked,
                    isActive: isActive,
                    canUnlock: canUnlock && !isUnlocked,
                    propCount: propCount,
                    totalEarned: state.totalEarned,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      if (isUnlocked) {
                        repo.switchCity(city.index);
                        Navigator.of(context).pop();
                      } else if (canUnlock) {
                        final ok = repo.unlockCity(city.index);
                        if (ok) {
                          repo.switchCity(city.index);
                          Navigator.of(context).pop();
                        }
                      }
                    },
                  ).animate(delay: Duration(milliseconds: i * 60))
                    .slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOut)
                    .fadeIn(duration: 200.ms);
                },
                childCount: kCities.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

class _CityCard extends StatelessWidget {
  final CityConfig city;
  final bool isUnlocked;
  final bool isActive;
  final bool canUnlock;
  final int propCount;
  final double totalEarned;
  final VoidCallback onTap;

  const _CityCard({
    required this.city, required this.isUnlocked, required this.isActive,
    required this.canUnlock, required this.propCount, required this.totalEarned, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = city.unlockCash > 0
        ? (totalEarned / city.unlockCash).clamp(0.0, 1.0)
        : 1.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: isUnlocked
              ? LinearGradient(colors: city.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight)
              : const LinearGradient(colors: [Color(0xFF1A2740), Color(0xFF243352)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? AppColors.gold
                : isUnlocked
                    ? city.gradient.last.withValues(alpha: 0.6)
                    : AppColors.divider,
            width: isActive ? 2.5 : 1,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: AppColors.gold.withValues(alpha: 0.3), blurRadius: 20)]
              : isUnlocked
                  ? [BoxShadow(color: city.gradient.first.withValues(alpha: 0.2), blurRadius: 10)]
                  : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Emoji + kilit
                    Row(
                      children: [
                        Text(city.emoji, style: const TextStyle(fontSize: 28)),
                        const Spacer(),
                        if (!isUnlocked)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('🔒', style: TextStyle(fontSize: 14)),
                          ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('AKTİF', style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.w900)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // İsim
                    Text(
                      city.name,
                      style: TextStyle(
                        color: isUnlocked ? Colors.white : AppColors.textSecondary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Nunito',
                        shadows: isUnlocked ? [const Shadow(color: Colors.black26, blurRadius: 4)] : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Mülk sayısı veya açıklama
                    Text(
                      isUnlocked
                          ? '$propCount mülk aktif'
                          : city.description.length > 40
                              ? '${city.description.substring(0, 40)}...'
                              : city.description,
                      style: TextStyle(
                        color: isUnlocked ? Colors.white70 : AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    // Kilit bilgisi veya aktif badge
                    if (!isUnlocked) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation(
                            canUnlock ? AppColors.success : AppColors.info,
                          ),
                          minHeight: 4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        canUnlock
                            ? '✅ Aç!'
                            : city.unlockCash > 0
                                ? 'Gereken: ${NumberFormatter.format(city.unlockCash)}'
                                : 'Prestij ×${city.prestigeRequired} gerekli',
                        style: TextStyle(
                          color: canUnlock ? AppColors.success : AppColors.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '⚡ ${city.specialEvent}',
                          style: const TextStyle(color: Colors.white70, fontSize: 8, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Koyu overlay (kilitli)
              if (!isUnlocked)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(19),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
