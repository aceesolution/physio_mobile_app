import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../waitlist/data/appointment_options_model.dart';
import 'billing_model.dart';

class BillingApiService {
  BillingApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AppointmentOptionsModel> fetchAppointmentOptions() async {
    final response = await _client.get(ApiEndpoints.appointmentOptions);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load billing options (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return AppointmentOptionsModel.fromJson(raw);
    }
    if (raw is Map) {
      return AppointmentOptionsModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /appointments/options.',
    );
  }

  Future<InvoicesResponseModel> fetchInvoices({
    int page = 1,
    String? from,
    String? to,
    String? payment,
    String? status,
    String? q,
    String? patient,
    String? appointment,
  }) async {
    final queryParams = <String, dynamic>{'page': page};

    void putIfNotEmpty(String key, String? value) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        queryParams[key] = trimmed;
      }
    }

    putIfNotEmpty('from', from);
    putIfNotEmpty('to', to);
    putIfNotEmpty('payment', payment);
    putIfNotEmpty('status', status);
    putIfNotEmpty('q', q);
    putIfNotEmpty('patient', patient);
    putIfNotEmpty('appointment', appointment);

    final response = await _client.get(
      ApiEndpoints.invoices,
      queryParameters: queryParams,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load invoices (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return InvoicesResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return InvoicesResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /invoices.',
    );
  }

  Future<List<PatientPackageModel>> fetchPatientPackages({
    String state = 'active',
    String? patient,
  }) async {
    final queryParams = <String, dynamic>{};
    if (state.trim().isNotEmpty) {
      queryParams['state'] = state.trim();
    }
    if (patient != null && patient.trim().isNotEmpty) {
      queryParams['patient'] = patient.trim();
    }

    final response = await _client.get(
      ApiEndpoints.patientPackages,
      queryParameters: queryParams,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load packages (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => PatientPackageModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /patient-packages.',
    );
  }

  Future<InvoiceDetailModel> createInvoice({
    required String patientId,
    String? appointmentId,
  }) async {
    final payload = <String, dynamic>{
      'patient': patientId.trim(),
      if (appointmentId != null && appointmentId.trim().isNotEmpty)
        'appointment': appointmentId.trim(),
    };

    final response = await _client.post(ApiEndpoints.invoices, data: payload);
    return _parseInvoiceDetail(response.statusCode ?? 0, response.data,
        fallbackError: 'Failed to create draft bill');
  }

  Future<InvoiceDetailModel> fetchInvoiceDetail(String id) async {
    final response = await _client.get(ApiEndpoints.invoiceDetail(id));
    return _parseInvoiceDetail(response.statusCode ?? 0, response.data,
        fallbackError: 'Failed to load bill detail');
  }

  Future<InvoiceDetailModel> patchInvoiceDraft(
    String id, {
    List<DraftLineInput>? items,
    String? priceCategoryId,
    String? manualDiscountType,
    String? manualDiscountValue,
    String? discountReason,
    String? buyerName,
    String? buyerPan,
    String? buyerAddress,
    String? notes,
  }) async {
    final payload = <String, dynamic>{};

    if (items != null) {
      payload['items'] = items
          .map(
            (line) => <String, dynamic>{
              if (line.serviceId != null && line.serviceId!.isNotEmpty)
                'service': line.serviceId,
              if (line.packageId != null && line.packageId!.isNotEmpty)
                'package': line.packageId,
              if (line.productId != null && line.productId!.isNotEmpty)
                'product': line.productId,
              'description': line.description,
              'qty': line.qty,
              if (line.rate != null && line.rate!.trim().isNotEmpty)
                'rate': line.rate!.trim(),
              'tax_type': line.taxType,
            },
          )
          .toList(growable: false);
    }
    if (priceCategoryId != null && priceCategoryId.trim().isNotEmpty) {
      payload['price_category'] = priceCategoryId.trim();
    }
    if (manualDiscountType != null && manualDiscountType.trim().isNotEmpty) {
      payload['manual_discount_type'] = manualDiscountType.trim();
    }
    if (manualDiscountValue != null) {
      payload['manual_discount_value'] = manualDiscountValue.trim().isEmpty
          ? '0.00'
          : manualDiscountValue.trim();
    }
    if (discountReason != null) {
      payload['discount_reason'] = discountReason.trim();
    }
    if (buyerName != null) {
      payload['buyer_name'] = buyerName.trim();
    }
    if (buyerPan != null) {
      payload['buyer_pan'] = buyerPan.trim();
    }
    if (buyerAddress != null) {
      payload['buyer_address'] = buyerAddress.trim();
    }
    if (notes != null) {
      payload['notes'] = notes.trim();
    }

    final response = await _client.patch(
      ApiEndpoints.invoiceDetail(id),
      data: payload,
    );
    return _parseInvoiceDetail(response.statusCode ?? 0, response.data,
        fallbackError: 'Failed to update draft bill');
  }

  Future<InvoiceDetailModel> issueInvoice(
    String id, {
    List<InvoicePaymentInput> payments = const <InvoicePaymentInput>[],
  }) async {
    final payload = <String, dynamic>{
      'payments': payments
          .map(
            (p) => <String, dynamic>{
              'amount': p.amount.trim(),
              'mode': p.mode.trim(),
              if (p.reference.trim().isNotEmpty)
                'reference': p.reference.trim(),
            },
          )
          .toList(growable: false),
    };

    final response = await _client.post(
      ApiEndpoints.invoiceIssue(id),
      data: payload,
    );
    return _parseInvoiceDetail(response.statusCode ?? 0, response.data,
        fallbackError: 'Failed to issue bill');
  }

  Future<void> deleteDraftInvoice(String id) async {
    final response = await _client.delete(ApiEndpoints.invoiceDetail(id));
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to discard draft bill (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<List<BillingServiceModel>> fetchServices() async {
    final response = await _client.get(ApiEndpoints.services);
    final raw = _ensureList(response.statusCode ?? 0, response.data,
        endpoint: '/services');
    return raw.map(BillingServiceModel.fromJson).toList(growable: false);
  }

  Future<List<BillingPriceCategoryModel>> fetchPriceCategories() async {
    final response = await _client.get(ApiEndpoints.priceCategories);
    final raw = _ensureList(response.statusCode ?? 0, response.data,
        endpoint: '/price-categories');
    return raw
        .map(BillingPriceCategoryModel.fromJson)
        .toList(growable: false);
  }

  Future<List<BillingPackageOptionModel>> fetchPackages() async {
    final response = await _client.get(ApiEndpoints.packages);
    final raw = _ensureList(response.statusCode ?? 0, response.data,
        endpoint: '/packages');
    return raw
        .map(BillingPackageOptionModel.fromJson)
        .toList(growable: false);
  }

  Future<List<BillingSellableItemModel>> fetchSellableItems({
    String? branchId,
  }) async {
    final queryParams = <String, dynamic>{};
    if (branchId != null && branchId.trim().isNotEmpty) {
      queryParams['branch'] = branchId.trim();
    }
    final response = await _client.get(
      ApiEndpoints.stockSellable,
      queryParameters: queryParams,
    );
    final raw = _ensureList(response.statusCode ?? 0, response.data,
        endpoint: '/stock/sellable');
    return raw.map(BillingSellableItemModel.fromJson).toList(growable: false);
  }

  Future<PatientBillingSummaryModel> fetchPatientBilling(
    String patientId,
  ) async {
    final response = await _client.get(
      ApiEndpoints.billingPatient,
      queryParameters: <String, dynamic>{'patient': patientId.trim()},
    );
    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load patient billing (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return PatientBillingSummaryModel.fromJson(raw);
    }
    if (raw is Map) {
      return PatientBillingSummaryModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }
    throw const ApiException(
      message: 'Unexpected response format from /billing/patient.',
    );
  }

  InvoiceDetailModel _parseInvoiceDetail(
    int statusCode,
    dynamic raw, {
    required String fallbackError,
  }) {
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(raw) ??
            '$fallbackError (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: raw,
      );
    }
    if (raw is Map<String, dynamic>) {
      return InvoiceDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return InvoiceDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }
    throw ApiException(message: 'Unexpected response format: $fallbackError.');
  }

  List<Map<String, dynamic>> _ensureList(
    int statusCode,
    dynamic raw, {
    required String endpoint,
  }) {
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(raw) ??
            'Failed to load $endpoint (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: raw,
      );
    }
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => item is Map<String, dynamic>
                ? item
                : Map<String, dynamic>.from(item),
          )
          .toList(growable: false);
    }
    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
