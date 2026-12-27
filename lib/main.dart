import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/routes/auth_gate.dart';
import 'app/routes/nav_bar_host.dart';
import 'app/theme/theme.dart';
import 'core/config/config.dart';
import 'core/widgets/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await AppOrientation.lockPortrait();
  AppSystemUi.apply();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      builder: (context, child) =>
          ClampedTextScale(child: child ?? const SizedBox.shrink()),
      home: const AuthGate(authenticatedChild: NavBarHost()),
    );
  }
}
