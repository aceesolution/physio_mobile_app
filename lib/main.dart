import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/localization/app_locale_controller.dart';
import 'app/routes/auth_gate.dart';
import 'app/routes/nav_bar_host.dart';
import 'app/theme/theme.dart';
import 'core/config/config.dart';
import 'core/widgets/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await AppLocaleController.instance.loadSavedLocale();
  await AppOrientation.lockPortrait();
  AppSystemUi.apply();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLocaleController.instance,
      builder: (context, _) {
        final locale = AppLocaleController.instance.locale;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocaleController.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(locale: locale),
          builder: (context, child) =>
              ClampedTextScale(child: child ?? const SizedBox.shrink()),
          home: const AuthGate(authenticatedChild: NavBarHost()),
        );
      },
    );
  }
}
