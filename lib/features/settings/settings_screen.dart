import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/number_formatter.dart';
import '../../data/repositories/game_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<GameRepository>();
    final state = repo.state;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.bgMedium,
        title: const Text('⚙️ Ayarlar',
          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Oyuncu istatistikleri
          _SectionTitle(emoji: '📊', title: 'İstatistikler'),
          _StatCard(stats: [
            ('💰', 'Toplam Kazanç', NumberFormatter.format(state.totalEarned)),
            ('💸', 'Toplam Harcama', NumberFormatter.format(state.totalSpent)),
            ('👆', 'Toplam Tap', '${state.totalTaps}'),
            ('⚡', 'Toplam Olay', '${state.totalEvents}'),
            ('💥', 'İflas Sayısı', '${state.totalBankruptcies}'),
            ('🔁', 'Prestij', '${state.prestigeCount}x (${NumberFormatter.formatMultiplier(state.prestigeMultiplier)})'),
            ('🔥', 'Günlük Seri', '${state.dailyStreak} gün'),
          ]),
          const SizedBox(height: 20),

          // Prestige
          _SectionTitle(emoji: '👑', title: 'Prestij'),
          _ActionCard(
            emoji: '🔄',
            title: 'Prestige Yap',
            subtitle: 'Sıfırla ama kalıcı ×${(2.0 + state.prestigeCount * 0.5).toStringAsFixed(1)} çarpanı kazan',
            color: AppColors.prestigePurple,
            onTap: () => _confirmPrestige(context, repo),
          ),
          const SizedBox(height: 20),

          // Kredi
          _SectionTitle(emoji: '🏦', title: 'Banka'),
          if (state.loan > 0)
            _ActionCard(
              emoji: '💳',
              title: 'Krediniz: ${NumberFormatter.format(state.loan)}',
              subtitle: 'Faiz birikimi: ${NumberFormatter.format(state.loanInterestAcc)} | ödeyebilirsin',
              color: AppColors.danger,
              onTap: () {
                repo.repayLoan(state.loan);
                HapticFeedback.mediumImpact();
              },
            ),
          _ActionCard(
            emoji: '📋',
            title: 'Kredi Çek',
            subtitle: 'Mevcut nakitinin %50\'si kadar, %30 faizle',
            color: AppColors.warning,
            onTap: () {
              repo.takeLoan(state.cash * 0.5);
              HapticFeedback.mediumImpact();
            },
          ),
          const SizedBox(height: 20),

          // Oyun hakkında
          _SectionTitle(emoji: 'ℹ️', title: 'Hakkında'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                const Text('👑 EMLAK İMPARATORLUĞU',
                  style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'Nunito')),
                const SizedBox(height: 4),
                const Text('Real Estate Empire',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 8),
                const Divider(color: AppColors.divider),
                const SizedBox(height: 8),
                const Text('v1.0.0 • Tolak Studio',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const Text('© 2024 Tolak Studio. Tüm hakları saklıdır.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Sıfırlama
          _SectionTitle(emoji: '⚠️', title: 'Tehlikeli Bölge'),
          _ActionCard(
            emoji: '🗑️',
            title: 'Kayıt Sil',
            subtitle: 'Tüm ilerleme silinir. Geri alınamaz!',
            color: AppColors.danger,
            onTap: () => _confirmDelete(context, repo),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _confirmPrestige(BuildContext context, GameRepository repo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('👑 Prestige Yap?',
          style: TextStyle(color: AppColors.gold, fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
        content: const Text(
          'Tüm ilerleme sıfırlanır ama kalıcı çarpan kazanırsın.\nBu karar büyük.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: AppColors.textMuted))),
          TextButton(
            onPressed: () {
              repo.prestige();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Prestige!', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, GameRepository repo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('⚠️ Kayıt Silinsin mi?',
          style: TextStyle(color: AppColors.danger, fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
        content: const Text('Bu işlem geri alınamaz!',
          style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(),
            child: const Text('Vazgeç', style: TextStyle(color: AppColors.textMuted))),
          TextButton(
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('SİL', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String emoji, title;
  const _SectionTitle({required this.emoji, required this.title});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text('$emoji $title',
      style: const TextStyle(color: AppColors.gold, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
  );
}

class _StatCard extends StatelessWidget {
  final List<(String, String, String)> stats;
  const _StatCard({required this.stats});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.divider),
    ),
    child: Column(
      children: stats.map((s) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Text(s.$1, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(child: Text(s.$2, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
            Text(s.$3, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w800, fontFamily: 'Nunito')),
          ],
        ),
      )).toList(),
    ),
  );
}

class _ActionCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({required this.emoji, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () { HapticFeedback.lightImpact(); onTap(); },
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800, fontFamily: 'Nunito')),
                Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.5), size: 16),
        ],
      ),
    ),
  );
}
