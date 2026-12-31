import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'stock_model.dart';

class StockApiService {
  StockApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<StockResponseModel> fetchStock({
    String? branch,
    String? category,
    bool lowOnly = false,
    String? q,
  }) async {
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedCategory = category?.trim() ?? '';
    final trimmedQ = q?.trim() ?? '';

    final query = <String, dynamic>{
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedCategory.isNotEmpty) 'category': trimmedCategory,
      if (lowOnly) 'low': '1',
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
    };

    final response = await _client.get(
      ApiEndpoints.stock,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load stock (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockResponseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /stock.',
    );
  }

  Future<List<StockCategoryModel>> fetchCategories() async {
    final response = await _client.get(ApiEndpoints.stockCategories);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load stock categories (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => StockCategoryModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /stock/categories.',
    );
  }

  Future<StockItemModel> createItem({
    required String name,
    required String unit,
    required num salePrice,
    String? sku,
    String? categoryId,
    String? taxType,
    num? reorderLevel,
    bool forSale = true,
    bool useInTreatment = false,
    String? notes,
  }) async {
    final trimmedSku = sku?.trim() ?? '';
    final trimmedCategory = categoryId?.trim() ?? '';
    final trimmedTax = taxType?.trim() ?? '';
    final trimmedNotes = notes?.trim() ?? '';

    final body = <String, dynamic>{
      'name': name.trim(),
      'sku': trimmedSku,
      if (trimmedCategory.isNotEmpty) 'category': trimmedCategory,
      'unit': unit.trim(),
      'sale_price': salePrice.toStringAsFixed(2),
      if (trimmedTax.isNotEmpty) 'tax_type': trimmedTax,
      if (reorderLevel != null) 'reorder_level': reorderLevel.toStringAsFixed(2),
      'for_sale': forSale,
      'use_in_treatment': useInTreatment,
      'notes': trimmedNotes,
    };

    final response = await _client.post(ApiEndpoints.stockItems, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to add item (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockItemModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockItemModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /stock/items.',
    );
  }

  Future<StockItemDetailModel> fetchItemDetail(String id) async {
    final endpoint = ApiEndpoints.stockItemDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load item details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockItemDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockItemDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<StockItemModel> updateItem({
    required String id,
    String? name,
    String? sku,
    String? categoryId,
    String? unit,
    num? salePrice,
    String? taxType,
    num? reorderLevel,
    bool? forSale,
    bool? useInTreatment,
    bool? active,
    String? notes,
  }) async {
    final endpoint = ApiEndpoints.stockItemDetail(id);
    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (sku != null) 'sku': sku.trim(),
      if (categoryId != null && categoryId.trim().isNotEmpty)
        'category': categoryId.trim(),
      if (unit != null) 'unit': unit.trim(),
      if (salePrice != null) 'sale_price': salePrice.toStringAsFixed(2),
      if (taxType != null && taxType.trim().isNotEmpty)
        'tax_type': taxType.trim(),
      if (reorderLevel != null) 'reorder_level': reorderLevel.toStringAsFixed(2),
      'for_sale': ?forSale,
      'use_in_treatment': ?useInTreatment,
      'active': ?active,
      if (notes != null) 'notes': notes.trim(),
    };

    final response = await _client.patch(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update item (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockItemModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockItemModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }

  Future<StockMovementModel> setOpeningStock({
    required String id,
    required String branchId,
    required num qty,
    required num cost,
  }) async {
    final endpoint = ApiEndpoints.stockItemOpening(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{
        'branch': branchId.trim(),
        'qty': qty.toStringAsFixed(2),
        'cost': cost.toStringAsFixed(2),
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to record opening stock (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockMovementModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockMovementModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<List<StockMovementModel>> fetchItemMovements({
    required String id,
    String? branchId,
  }) async {
    final endpoint = ApiEndpoints.stockItemMovements(id);
    final trimmedBranch = branchId?.trim() ?? '';
    final response = await _client.get(
      endpoint,
      queryParameters: trimmedBranch.isNotEmpty
          ? <String, dynamic>{'branch': trimmedBranch}
          : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load stock movements (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => StockMovementModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<StockMovementModel> adjustItemStock({
    required String id,
    required String branchId,
    required String reason,
    String? note,
    num? qty,
    num? counted,
  }) async {
    final endpoint = ApiEndpoints.stockItemAdjust(id);
    final body = <String, dynamic>{
      'branch': branchId.trim(),
      'reason': reason.trim(),
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      if (qty != null) 'qty': qty.toStringAsFixed(2),
      if (counted != null) 'counted': counted.toStringAsFixed(2),
    };

    final response = await _client.post(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to adjust stock (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockMovementModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockMovementModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<List<StockItemModel>> fetchItems({bool? active, String? q}) async {
    final trimmedQ = q?.trim() ?? '';
    final query = <String, dynamic>{
      if (active != null) 'active': active ? '1' : '0',
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
    };

    final response = await _client.get(
      ApiEndpoints.stockItems,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load stock items (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => StockItemModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /stock/items.',
    );
  }

  Future<StockPurchasesResponseModel> fetchPurchases({
    String? branch,
    bool dueOnly = false,
    int page = 1,
    String? q,
    String? supplier,
  }) async {
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedQ = q?.trim() ?? '';
    final trimmedSupplier = supplier?.trim() ?? '';

    final query = <String, dynamic>{
      'page': page,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (dueOnly) 'due': '1',
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
      if (trimmedSupplier.isNotEmpty) 'supplier': trimmedSupplier,
    };

    final response = await _client.get(
      ApiEndpoints.stockPurchases,
      queryParameters: query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load purchases (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockPurchasesResponseModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockPurchasesResponseModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    throw const ApiException(
      message: 'Unexpected response format from /stock/purchases.',
    );
  }

  Future<StockPurchaseDetailModel> createPurchase({
    required String supplierId,
    required String branchId,
    required List<({String itemId, num qty, num rate, String? taxType})> lines,
    String? date,
    String? billNo,
    String? notes,
    num? paymentAmount,
    String? paymentMode,
    String? paymentReference,
  }) async {
    final trimmedDate = date?.trim() ?? '';
    final trimmedBill = billNo?.trim() ?? '';
    final trimmedNotes = notes?.trim() ?? '';
    final trimmedPayMode = paymentMode?.trim() ?? '';
    final trimmedPayRef = paymentReference?.trim() ?? '';

    final body = <String, dynamic>{
      'supplier': supplierId.trim(),
      'branch': branchId.trim(),
      if (trimmedDate.isNotEmpty) 'date': trimmedDate,
      if (trimmedBill.isNotEmpty) 'bill_no': trimmedBill,
      if (trimmedNotes.isNotEmpty) 'notes': trimmedNotes,
      'lines': lines
          .map(
            (line) => <String, dynamic>{
              'item': line.itemId.trim(),
              'qty': line.qty.toStringAsFixed(2),
              'rate': line.rate.toStringAsFixed(2),
              if (line.taxType != null && line.taxType!.trim().isNotEmpty)
                'tax_type': line.taxType!.trim(),
            },
          )
          .toList(growable: false),
      if (paymentAmount != null && paymentAmount > 0)
        'payment': <String, dynamic>{
          'amount': paymentAmount.toStringAsFixed(2),
          if (trimmedPayMode.isNotEmpty) 'mode': trimmedPayMode,
          if (trimmedPayRef.isNotEmpty) 'reference': trimmedPayRef,
        },
    };

    final response = await _client.post(
      ApiEndpoints.stockPurchases,
      data: body,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to save purchase (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockPurchaseDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockPurchaseDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /stock/purchases.',
    );
  }

  Future<StockPurchaseDetailModel> fetchPurchaseDetail(String id) async {
    final endpoint = ApiEndpoints.stockPurchaseDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load purchase details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockPurchaseDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockPurchaseDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<StockPurchaseReturnModel> returnPurchase({
    required String id,
    required String date,
    required String reason,
    required List<({String purchaseItemId, num qty})> lines,
  }) async {
    final endpoint = ApiEndpoints.stockPurchaseReturn(id);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{
        'date': date.trim(),
        'reason': reason.trim(),
        'lines': lines
            .map(
              (line) => <String, dynamic>{
                'purchase_item': line.purchaseItemId.trim(),
                'qty': line.qty.toStringAsFixed(2),
              },
            )
            .toList(growable: false),
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to return purchase items (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockPurchaseReturnModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockPurchaseReturnModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<List<StockSupplierModel>> fetchSuppliers({
    bool? active,
    String? q,
  }) async {
    final trimmedQ = q?.trim() ?? '';
    final query = <String, dynamic>{
      if (active != null) 'active': active ? '1' : '0',
      if (trimmedQ.isNotEmpty) 'q': trimmedQ,
    };

    final response = await _client.get(
      ApiEndpoints.stockSuppliers,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load suppliers (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => StockSupplierModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /stock/suppliers.',
    );
  }

  Future<StockSupplierPaymentModel> paySupplier({
    required String supplierId,
    required num amount,
    required String mode,
    required String branchId,
    required String date,
    String? reference,
    String? purchaseId,
  }) async {
    final endpoint = ApiEndpoints.stockSupplierPay(supplierId);
    final trimmedRef = reference?.trim() ?? '';
    final trimmedPurchase = purchaseId?.trim() ?? '';

    final body = <String, dynamic>{
      'amount': amount.toStringAsFixed(2),
      'mode': mode.trim(),
      'branch': branchId.trim(),
      'date': date.trim(),
      if (trimmedRef.isNotEmpty) 'reference': trimmedRef,
      if (trimmedPurchase.isNotEmpty) 'purchase': trimmedPurchase,
    };

    final response = await _client.post(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to record supplier payment (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockSupplierPaymentModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockSupplierPaymentModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from POST $endpoint.',
    );
  }

  Future<StockSupplierModel> createSupplier({
    required String name,
    String? phone,
    String? pan,
    String? address,
    String? notes,
    bool active = true,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'phone': phone?.trim() ?? '',
      'pan': pan?.trim() ?? '',
      'address': address?.trim() ?? '',
      'notes': notes?.trim() ?? '',
      'active': active,
    };

    final response = await _client.post(
      ApiEndpoints.stockSuppliers,
      data: body,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to add supplier (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockSupplierModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockSupplierModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /stock/suppliers.',
    );
  }

  Future<StockSupplierDetailModel> fetchSupplierDetail(String id) async {
    final endpoint = ApiEndpoints.stockSupplierDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load supplier details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockSupplierDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockSupplierDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<StockSupplierModel> updateSupplier({
    required String id,
    String? name,
    String? phone,
    String? pan,
    String? address,
    String? notes,
    bool? active,
  }) async {
    final endpoint = ApiEndpoints.stockSupplierDetail(id);
    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (pan != null) 'pan': pan.trim(),
      if (address != null) 'address': address.trim(),
      if (notes != null) 'notes': notes.trim(),
      'active': ?active,
    };

    final response = await _client.patch(endpoint, data: body);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update supplier (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return StockSupplierModel.fromJson(raw);
    }
    if (raw is Map) {
      return StockSupplierModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(
      message: 'Unexpected response format from PATCH $endpoint.',
    );
  }

  Future<void> voidSupplierPayment({
    required String paymentId,
    required String reason,
  }) async {
    final endpoint = ApiEndpoints.stockSupplierPaymentVoid(paymentId);
    final response = await _client.post(
      endpoint,
      data: <String, dynamic>{'reason': reason.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to void supplier payment (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }
}
