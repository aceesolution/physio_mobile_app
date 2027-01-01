import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class ApiEndpoints {
  static String get baseUrl =>
      dotenv.isInitialized ? (dotenv.env['BASE_URL']?.trim() ?? '') : '';

  static const String passwordLogin = '/auth/password/login';
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String verify2fa = '/auth/2fa/verify';
  static const String refreshToken = '/auth/token/refresh';
  static const String authMe = '/auth/me';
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
  static const String recall = '/recall';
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
  static const String referrals = '/referrals';
  static String referralDetail(String id) => '/referrals/${id.trim()}';
  static String referralStatus(String id) => '/referrals/${id.trim()}/status';
  static const String referralOptions = '/referrals/options';
  static const String referralReport = '/referrals/report';
  static const String referralSettings = '/settings/referrals';
  static const String notificationTemplates = '/settings/notification-templates';
  static String notificationTemplateDetail(String id) =>
      '/settings/notification-templates/${id.trim()}';
  static const String doctors = '/doctors';
  static String doctorDetail(String id) => '/doctors/${id.trim()}';
  static String doctorDisable(String id) => '/doctors/${id.trim()}/disable';
  static const String doctorsPortal = '/doctors/portal';
  static const String doctorsGreeting = '/doctors/greeting';
  static const String doctorsChoices = '/doctors/choices';
  static const String stock = '/stock';
  static const String stockCategories = '/stock/categories';
  static String stockCategoryDetail(String id) =>
      '/stock/categories/${id.trim()}';
  static const String stockItems = '/stock/items';
  static String stockItemDetail(String id) => '/stock/items/${id.trim()}';
  static String stockItemOpening(String id) =>
      '/stock/items/${id.trim()}/opening';
  static String stockItemAdjust(String id) =>
      '/stock/items/${id.trim()}/adjust';
  static String stockItemMovements(String id) =>
      '/stock/items/${id.trim()}/movements';
  static const String stockPurchases = '/stock/purchases';
  static String stockPurchaseDetail(String id) =>
      '/stock/purchases/${id.trim()}';
  static String stockPurchaseReturn(String id) =>
      '/stock/purchases/${id.trim()}/return';
  static const String stockSuppliers = '/stock/suppliers';
  static String stockSupplierDetail(String id) =>
      '/stock/suppliers/${id.trim()}';
  static String stockSupplierPay(String id) =>
      '/stock/suppliers/${id.trim()}/pay';
  static String stockSupplierPaymentVoid(String id) =>
      '/stock/supplier-payments/${id.trim()}/void';
  static const String reports = '/reports';
  static String reportDetail(String key) => '/reports/${key.trim()}';
  static String reportExport(String key) => '/reports/${key.trim()}/export';
  static const String campaigns = '/campaigns';
  static const String campaignPresets = '/campaigns/presets';
  static String campaignDetail(String id) => '/campaigns/${id.trim()}';
  static String campaignPreview(String id) => '/campaigns/${id.trim()}/preview';
  static const String auditEvents = '/audit-events';
  static const String auditEventOptions = '/audit-events/options';
  static const String invoices = '/invoices';
  static String invoiceDetail(String id) => '/invoices/${id.trim()}';
  static String invoiceIssue(String id) => '/invoices/${id.trim()}/issue';
  static const String services = '/services';
  static const String priceCategories = '/price-categories';
  static const String packages = '/packages';
  static const String stockSellable = '/stock/sellable';
  static const String billingPatient = '/billing/patient';
  static const String patientPackages = '/patient-packages';
}
