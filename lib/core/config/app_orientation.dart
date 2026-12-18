import 'package:flutter/services.dart';

/// Orientation lock utilities for the phone-only portrait application.
abstract final class AppOrientation {
  /// Locks the application to portrait-up orientation.
  ///
  /// Call from `main()` after `WidgetsFlutterBinding.ensureInitialized()`.
  static Future<void> lockPortrait() {
    return SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);
  }
}
