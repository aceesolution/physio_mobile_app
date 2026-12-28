import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class ApiEndpoints {
  static String get baseUrl =>
      dotenv.isInitialized ? (dotenv.env['BASE_URL']?.trim() ?? '') : '';

  static const String passwordLogin = '/auth/password/login';
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String verify2fa = '/auth/2fa/verify';
  static const String refreshToken = '/auth/token/refresh';
  static const String dashboard = '/dashboard';
  static const String appointmentOptions = '/appointments/options';
  static const String appointmentRequests = '/appointment-requests';
  static const String patients = '/patients';
  static String patientDetail(String id) => '/patients/${id.trim()}';
  static const String conditions = '/conditions';
  static String conditionDetail(String id) => '/conditions/${id.trim()}';
  static const String exercises = '/exercises';
  static String exerciseDetail(String id) => '/exercises/${id.trim()}';
  static const String enquiries = '/enquiries';
  static String enquiryDetail(String id) => '/enquiries/${id.trim()}';
  static const String waitlist = '/waitlist';
  static String waitlistDetail(String id) => '/waitlist/${id.trim()}';
}
