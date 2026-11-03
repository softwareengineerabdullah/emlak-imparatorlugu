import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../data/repositories/game_repository.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  // Tüm başarım tanımları
  static const _all = [
    _Ach('ilk_adim',      '🏠', 'İlk Adım',          'İlk mülkünü satın al',                    'Mülk', '+500₺'),
    _Ach('ev_sahibi',     '🏘️', 'Ev Sahibi',          '5 farklı mülk türü aç',                   'Mülk', '+5% kira'),
    _Ach('landlord',      '🏙️', 'Landlord',           '10 farklı mülk türü aç',                  'Mülk', '+10% kira'),
    _Ach('imparator',     '👑', 'İmparator',           'Tüm 12 mülk türünü aç',                   'Mülk', '+25% kira'),
    _Ach('ilk_milyoner',  '💰', 'İlk Milyoner',        '1.000.000₺ nakite ulaş',                  'Para', '2x boost 1sa'),
    _Ach('milyarder',     '💎', 'Milyarder',           '1 Milyar₺ biriktir',                      'Para', 'Özel çerçeve'),
    _Ach('para_makinesi', '🤑', 'Para Makinesi',       'Saniyede 1M₺ kazanmaya başla',             'Para', '+20% pasif'),
    _Ach('istanbul_fatihi','🌉','İstanbul Fatihi',      'İstanbul\'da 8 mülk sahibi ol',            'Şehir', 'Ankara indirimi'),
    _Ach('vatansever',    '🇹🇷','Vatansever',           '7 Türkiye şehrini aç',                    'Şehir', '+30% TR geliri'),
    _Ach('uzay_baronu',   '🌕', 'Uzay Baronu',         'Ay Üssü\'ne ulaş',                        'Şehir', 'Uzay teması'),
    _Ach('firsatci',      '⚡', 'Fırsatçı',            'İflas eşiğinden geri dön',                 'Karar', '+10% kira'),
    _Ach('guclu_ayaga_kalk','💪','Güçlü Ayağa Kalk',   'İflas sonrası oyuna devam et',             'İflas', '+20% başlangıç'),
    _Ach('sabir',         '⏰', 'Sabır...',            '7 gün üst üste giriş yap',                'Giriş', 'Haftalık bonus'),
    _Ach('bagimli',       '🔥', 'Bağımlı!',            '30 gün üst üste giriş yap',               'Giriş', '+10% kalıcı'),
  ];

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final unlocked = repo.state.unlockedAchievements;
    final unlockedCount = _all.where((a) => unlocked.contains(a.id)).length;
    final categories = _all.map((a) => a.category).toSet().toList();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.bgMedium,
            pinned: true,
            expandedHeight: 110,
            flexibleSpace: FlexibleSpaceBar(
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🏆 Başarımlar',
                    style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 18)),
                  Text('$unlockedCount/${_all.length} kazanıldı',
                    style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A3252), AppColors.bgDark],
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          // Progress bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: unlockedCount / _all.length,
                      backgroundColor: AppColors.bgCard,
                      valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${(unlockedCount / _all.length * 100).toStringAsFixed(0)}% tamamlandı',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          // Kategori bazlı başarımlar
          for (final cat in categories) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(cat,
                  style: const TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final catAchs = _all.where((a) => a.category == cat).toList();
                    if (i >= catAchs.length) return null;
                    final ach = catAchs[i];
                    final isUnlocked = unlocked.contains(ach.id);
                    return _AchievementTile(ach: ach, isUnlocked: isUnlocked)
                        .animate(delay: Duration(milliseconds: i * 80))
                        .scale(begin: const Offset(0.8, 0.8), duration: 300.ms, curve: Curves.easeOut)
                        .fadeIn(duration: 200.ms);
                  },
                  childCount: _all.where((a) => a.category == cat).length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.4,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _Ach {
  final String id, emoji, title, description, category, reward;
  const _Ach(this.id, this.emoji, this.title, this.description, this.category, this.reward);
}

class _AchievementTile extends StatelessWidget {
  final _Ach ach;
  final bool isUnlocked;
  const _AchievementTile({required this.ach, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: isUnlocked
            ? const LinearGradient(colors: [Color(0xFF1A3252), Color(0xFF243352)])
            : null,
        color: isUnlocked ? null : AppColors.bgMedium.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? AppColors.gold.withValues(alpha: 0.5) : AppColors.divider,
          width: isUnlocked ? 1.5 : 1,
        ),
        boxShadow: isUnlocked
            ? [BoxShadow(color: AppColors.gold.withValues(alpha: 0.1), blurRadius: 12)]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isUnlocked ? ach.emoji : '🔒',
                style: TextStyle(fontSize: isUnlocked ? 24 : 20,
                  color: isUnlocked ? null : Colors.white24),
              ),
              const Spacer(),
              if (isUnlocked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('✓', style: TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.w900)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isUnlocked ? ach.title : '???',
            style: TextStyle(
              color: isUnlocked ? AppColors.textPrimary : AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              isUnlocked ? ach.description : 'Gizli başarım',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 9, height: 1.3),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          if (isUnlocked)
            Text(
              '🎁 ${ach.reward}',
              style: const TextStyle(color: AppColors.gold, fontSize: 9, fontWeight: FontWeight.w700),
            ),
        ],
      ),
    );
  }
}
