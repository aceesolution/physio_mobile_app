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
  static const String appointments = '/appointments';
  static String appointmentDetail(String id) => '/appointments/${id.trim()}';
  static String appointmentStatus(String id) =>
      '/appointments/${id.trim()}/status';
  static const String appointmentCalendar = '/appointments/calendar';
  static const String appointmentSlots = '/appointments/slots';
  static const String appointmentSeries = '/appointments/series';
  static const String appointmentOptions = '/appointments/options';
  static const String appointmentRequests = '/appointment-requests';
  static const String patients = '/patients';
  static const String patientDuplicates = '/patients/duplicates';
  static const String patientPhysios = '/patients/physios';
  static const String patientFormSettings = '/settings/patient-form';
  static String patientDetail(String id) => '/patients/${id.trim()}';
  static const String conditions = '/conditions';
  static String conditionDetail(String id) => '/conditions/${id.trim()}';
  static const String exercises = '/exercises';
  static String exerciseDetail(String id) => '/exercises/${id.trim()}';
  static const String enquiries = '/enquiries';
  static String enquiryDetail(String id) => '/enquiries/${id.trim()}';
  static const String waitlist = '/waitlist';
  static String waitlistDetail(String id) => '/waitlist/${id.trim()}';
  static const String classes = '/classes';
  static String classDetail(String id) => '/classes/${id.trim()}';
  static String classCancel(String id) => '/classes/${id.trim()}/cancel';
  static String classRoster(String id) => '/classes/${id.trim()}/roster';
  static String classRosterItem(String classId, String bookingId) =>
      '/classes/${classId.trim()}/roster/${bookingId.trim()}';
  static const String daybook = '/daybook';
  static const String daybookMonth = '/daybook/month';
  static const String daybookVisitCheck = '/daybook/visit-check';
  static const String daybookVisits = '/daybook/visits';
  static String daybookVisitUndo(String id) =>
      '/daybook/visits/${id.trim()}/undo';
  static const String daybookClose = '/daybook/close';
  static const String daybookReopen = '/daybook/reopen';
  static const String daybookAccountingExport = '/daybook/accounting-export';
  static const String accountingSettings = '/settings/accounting';
  static const String expenseCategories = '/expense-categories';
  static String expenseCategoryDetail(String id) =>
      '/expense-categories/${id.trim()}';
  static const String expenses = '/expenses';
  static String expenseDetail(String id) => '/expenses/${id.trim()}';
  static String expenseRemove(String id) => '/expenses/${id.trim()}/remove';
}
