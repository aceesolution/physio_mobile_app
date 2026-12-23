import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class ApiEndpoints {
  static String get baseUrl =>
      dotenv.isInitialized ? (dotenv.env['BASE_URL']?.trim() ?? '') : '';

  static const String passwordLogin = '/auth/password/login';
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String verify2fa = '/auth/2fa/verify';
  static const String dashboard = '/dashboard';
  static const String appointmentOptions = '/appointments/options';
  static const String appointmentRequests = '/appointment-requests';
}
