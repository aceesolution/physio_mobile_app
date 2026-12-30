import 'package:dio/dio.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'daybook_model.dart';

class DayBookApiService {
  DayBookApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<DayBookResponseModel> fetchDayBook({
    String? date,
    String? branch,
    String? physio,
    String? mode,
  }) async {
    final trimmedDate = date?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';
    final trimmedMode = mode?.trim() ?? '';

    final query = <String, dynamic>{
      if (trimmedDate.isNotEmpty) 'date': trimmedDate,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
      if (trimmedMode.isNotEmpty) 'mode': trimmedMode,
    };

    final response = await _client.get(
      ApiEndpoints.daybook,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load day book (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DayBookResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return DayBookResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /daybook.',
    );
  }

  Future<DayBookMonthResponseModel> fetchMonth({
    String? branch,
    int? month,
    int? year,
  }) async {
    final trimmedBranch = branch?.trim() ?? '';

    final query = <String, dynamic>{
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'month': ?month,
      'year': ?year,
    };

    final response = await _client.get(
      ApiEndpoints.daybookMonth,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load monthly day book (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DayBookMonthResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return DayBookMonthResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /daybook/month.',
    );
  }

  Future<DayBookVisitCheckModel> fetchVisitCheck({
    required String patientId,
  }) async {
    final trimmedPatient = patientId.trim();
    final response = await _client.get(
      ApiEndpoints.daybookVisitCheck,
      queryParameters: <String, dynamic>{'patient': trimmedPatient},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to check patient visit (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DayBookVisitCheckModel.fromJson(raw);
    }
    if (raw is Map) {
      return DayBookVisitCheckModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /daybook/visit-check.',
    );
  }

  Future<DayBookRecordVisitResultModel> recordVisit({
    required String patientId,
    String? branchId,
    String? physioId,
    String? packageId,
    bool again = false,
  }) async {
    final trimmedBranch = branchId?.trim() ?? '';
    final trimmedPhysio = physioId?.trim() ?? '';
    final trimmedPackage = packageId?.trim() ?? '';

    final body = <String, dynamic>{
      'patient': patientId.trim(),
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
      if (trimmedPackage.isNotEmpty) 'package': trimmedPackage,
      if (again) 'again': true,
    };

    final response = await _client.post(ApiEndpoints.daybookVisits, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to record visit (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DayBookRecordVisitResultModel.fromJson(raw);
    }
    if (raw is Map) {
      return DayBookRecordVisitResultModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from /daybook/visits.',
    );
  }

  Future<void> undoVisit({
    required String appointmentId,
    required String reason,
  }) async {
    final endpoint = ApiEndpoints.daybookVisitUndo(appointmentId);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'reason': reason.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to undo visit (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<DayBookClosingRecordModel> closeDay({
    required String branchId,
    required String date,
    Map<String, int>? denominations,
    num? countedCash,
    String? note,
  }) async {
    final trimmedNote = note?.trim() ?? '';
    final body = <String, dynamic>{
      'branch': branchId.trim(),
      'date': date.trim(),
      if (denominations != null && denominations.isNotEmpty)
        'denominations': denominations,
      'counted_cash': ?countedCash,
      if (trimmedNote.isNotEmpty) 'note': trimmedNote,
    };

    final response = await _client.post(ApiEndpoints.daybookClose, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to close day (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return DayBookClosingRecordModel.fromJson(raw);
    }
    if (raw is Map) {
      return DayBookClosingRecordModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /daybook/close.',
    );
  }

  Future<void> reopenDay({
    required String branchId,
    required String date,
    required String reason,
  }) async {
    final response = await _client.post(
      ApiEndpoints.daybookReopen,
      data: <String, dynamic>{
        'branch': branchId.trim(),
        'date': date.trim(),
        'reason': reason.trim(),
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to reopen day (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<AccountingSettingsModel> fetchAccountingSettings() async {
    final response = await _client.get(ApiEndpoints.accountingSettings);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load accounting settings (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AccountingSettingsModel.fromJson(raw);
    }
    if (raw is Map) {
      return AccountingSettingsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /settings/accounting.',
    );
  }

  Future<String> fetchAccountingExport({
    required String from,
    required String to,
    required String kind,
    String? branchId,
  }) async {
    final trimmedBranch = branchId?.trim() ?? '';
    final query = <String, dynamic>{
      'from': from.trim(),
      'to': to.trim(),
      'kind': kind.trim(),
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
    };

    final response = await _client.get(
      ApiEndpoints.daybookAccountingExport,
      queryParameters: query,
      options: Options(
        responseType: ResponseType.plain,
        headers: const <String, String>{'Accept': '*/*'},
      ),
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to export accounting vouchers (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is String) return raw;
    if (raw != null) return raw.toString();
    return '';
  }

  Future<List<ExpenseCategoryModel>> fetchExpenseCategories() async {
    final response = await _client.get(ApiEndpoints.expenseCategories);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load expense categories (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (e) => ExpenseCategoryModel.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /expense-categories.',
    );
  }

  Future<ExpenseCategoryModel> createExpenseCategory({
    required String name,
    bool active = true,
    int sort = 0,
  }) async {
    final response = await _client.post(
      ApiEndpoints.expenseCategories,
      data: <String, dynamic>{
        'name': name.trim(),
        'active': active,
        'sort': sort,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create expense category (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExpenseCategoryModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExpenseCategoryModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /expense-categories.',
    );
  }

  Future<ExpenseCategoryModel> updateExpenseCategory({
    required String id,
    String? name,
    bool? active,
    int? sort,
  }) async {
    final endpoint = ApiEndpoints.expenseCategoryDetail(id);
    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      'active': ?active,
      'sort': ?sort,
    };

    final response = await _client.patch(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update expense category (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExpenseCategoryModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExpenseCategoryModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }

  Future<void> deleteExpenseCategory({required String id}) async {
    final endpoint = ApiEndpoints.expenseCategoryDetail(id);
    final response = await _client.delete(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to delete expense category (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<ExpensesResponseModel> fetchExpenses({
    int page = 1,
    String? from,
    String? to,
    String? category,
    String? branchId,
  }) async {
    final trimmedFrom = from?.trim() ?? '';
    final trimmedTo = to?.trim() ?? '';
    final trimmedCategory = category?.trim() ?? '';
    final trimmedBranch = branchId?.trim() ?? '';

    final query = <String, dynamic>{
      'page': page,
      if (trimmedFrom.isNotEmpty) 'from': trimmedFrom,
      if (trimmedTo.isNotEmpty) 'to': trimmedTo,
      if (trimmedCategory.isNotEmpty) 'category': trimmedCategory,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
    };

    final response = await _client.get(
      ApiEndpoints.expenses,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load expenses (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExpensesResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExpensesResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /expenses.',
    );
  }

  Future<ExpenseModel> createExpense({
    required String date,
    required String categoryId,
    required num amount,
    required String mode,
    String? branchId,
    String? paidTo,
    String? reference,
    String? note,
  }) async {
    final trimmedBranch = branchId?.trim() ?? '';
    final body = <String, dynamic>{
      'date': date.trim(),
      'category': categoryId.trim(),
      'amount': amount.toStringAsFixed(2),
      'mode': mode.trim(),
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      'paid_to': paidTo?.trim() ?? '',
      'reference': reference?.trim() ?? '',
      'note': note?.trim() ?? '',
    };

    final response = await _client.post(ApiEndpoints.expenses, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to save expense (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExpenseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExpenseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /expenses.',
    );
  }

  Future<ExpenseModel> updateExpense({
    required String id,
    String? date,
    String? categoryId,
    num? amount,
    String? mode,
    String? branchId,
    String? paidTo,
    String? reference,
    String? note,
  }) async {
    final trimmedId = id.trim();
    final endpoint = ApiEndpoints.expenseDetail(trimmedId);
    final body = <String, dynamic>{
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
      if (categoryId != null && categoryId.trim().isNotEmpty)
        'category': categoryId.trim(),
      if (amount != null) 'amount': amount.toStringAsFixed(2),
      if (mode != null && mode.trim().isNotEmpty) 'mode': mode.trim(),
      if (branchId != null && branchId.trim().isNotEmpty)
        'branch': branchId.trim(),
      if (paidTo != null) 'paid_to': paidTo.trim(),
      if (reference != null) 'reference': reference.trim(),
      if (note != null) 'note': note.trim(),
    };

    final response = await _client.patch(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update expense (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExpenseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExpenseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }

  Future<void> removeExpense({
    required String id,
    required String reason,
  }) async {
    final endpoint = ApiEndpoints.expenseRemove(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'reason': reason.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to remove expense (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }
}
