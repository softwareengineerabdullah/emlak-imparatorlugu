import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'core/constants/app_theme.dart';
import 'data/repositories/game_repository.dart';
import 'features/splash/splash_screen.dart';
import 'features/game/game_screen.dart';
import 'features/bankruptcy/bankruptcy_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // AdMob başlat — bu olmadan Android'de crash var
  await MobileAds.instance.initialize();

  // Sadece dikey yönlendirme
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar şeffaf
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A1628),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const EmlakImparatorluguApp());
}

class EmlakImparatorluguApp extends StatelessWidget {
  const EmlakImparatorluguApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameRepository()..init(),
      child: MaterialApp(
        title: 'Emlak İmparatorluğu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        initialRoute: '/splash',
        routes: {
          '/splash':     (_) => const SplashScreen(),
          '/game':       (_) => const GameScreen(),
          '/bankruptcy': (_) => const BankruptcyScreen(),
        },
      ),
    );
  }
}
