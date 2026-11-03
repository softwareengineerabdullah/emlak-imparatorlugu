import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

const List<_News> _kNews = [
  _News('📰 İstanbul\'da konut fiyatları rekor kırdı! +%23', true),
  _News('📰 UYARI: Piyasa balonu riski uzmanları endişelendiriyor', false),
  _News('📰 Merkez Bankası faizleri son 5 yılın en düşüğüne indi', true),
  _News('📰 Büyük emlak şirketleri iflasın eşiğinde!', false),
  _News('📰 Yabancı yatırımcılar Türkiye\'ye akın ediyor', true),
  _News('📰 Kira ödemeleri durdu — kiracı krizi büyüyor', false),
  _News('📰 İnşaat sektörü %40 büyüdü — rekor yıl!', true),
  _News('📰 Faiz oranları kritik seviyede: %60!', false),
  _News('📰 Turizm rekoru: 50M ziyaretçi, otel doluluk %98', true),
  _News('📰 Bir adam gökdelenini satarak Ay\'a gitmiş', null),
  _News('📰 Dubai\'de Türk yatırımcılara özel bölge açıldı', true),
  _News('📰 Deprem bölgesinde konut değerleri %80 düştü', false),
  _News('📰 Teknoloji parkı açıldı — bölge mülkleri 3x değerlendi', true),
  _News('📰 Vergi denetimleri yoğunlaşıyor — belgelerinizi hazırlayın!', false),
  _News('📰 Yeni metro hattı açıldı: güzergah üzeri 2x değer', true),
  _News('📰 Yapay zeka emlakçı dönemini sona erdirebilir mi?', null),
  _News('📰 Güney Kıbrıs\'ta özel serbest ticaret bölgesi açıldı', true),
  _News('📰 Konut arzı tarihin en düşüğünde — fiyatlar uçabilir', false),
  _News('📰 Monaco\'da m² fiyatı 150.000€\'yu aştı — dünya rekoru!', null),
  _News('📰 Büyük yatırımcı piyasaya giriyor... dikkatli olun', null),
];

class _News {
  final String text;
  final bool? isGood; // null = nötr
  const _News(this.text, this.isGood);
}

class NewsTicker extends StatefulWidget {
  const NewsTicker({super.key});

  @override
  State<NewsTicker> createState() => _NewsTickerState();
}

class _NewsTickerState extends State<NewsTicker>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _offset;
  int _currentIndex = 0;
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _currentIndex = _rng.nextInt(_kNews.length);
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 12));
    _offset = Tween<double>(begin: 1.0, end: -0.4).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.linear),
    );
    _ctrl.forward();
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _currentIndex = (_currentIndex + 1) % _kNews.length);
        _ctrl.reset();
        _ctrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final news = _kNews[_currentIndex];
    final color = news.isGood == null
        ? AppColors.textSecondary
        : news.isGood!
            ? AppColors.success
            : AppColors.danger;

    return Container(
      height: 28,
      color: AppColors.bgMedium.withValues(alpha: 0.9),
      child: Row(
        children: [
          // Label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            color: AppColors.gold.withValues(alpha: 0.15),
            alignment: Alignment.center,
            child: const Text(
              '📡 CANLI',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 2),
          // Kayan metin
          Expanded(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => FractionalTranslation(
                  translation: Offset(_offset.value, 0),
                  child: Text(
                    news.text,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    softWrap: false,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
