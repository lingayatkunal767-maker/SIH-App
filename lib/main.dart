import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sih_app/l10n/app_localizations.dart';

import 'core/providers/locale_provider.dart';
import 'core/services/supabase_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/services/realtime_service.dart';
import 'features/auth/views/splash_screen.dart';
import 'features/jago/widgets/global_jago_fab.dart';

final _navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.init();

  PushNotificationService().navigatorKey = _navigatorKey;
  await PushNotificationService().initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => RealtimeService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch locale but rebuild only the Localizations wrapper, not the Navigator
    final locale = context.select<LocaleProvider, Locale?>(
      (p) => p.locale,
    );

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Unified Scholarship',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4B2127),
          primary: const Color(0xFF4B2127),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      locale: locale,
      supportedLocales: L10n.all,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      builder: (context, child) {
        return GlobalJagoFab(
          navigatorKey: _navigatorKey,
          child: child,
        );
      },
      home: const SplashScreen(),
    );
  }
}
