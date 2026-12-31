String _str(dynamic value) => value is String ? value.trim() : '';

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

num _num(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim()) ?? 0;
  return 0;
}

bool _bool(dynamic value) => value is bool ? value : false;

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const <String, dynamic>{};
}

class StockResponseModel {
  const StockResponseModel({
    required this.rows,
    required this.value,
    required this.low,
    required this.branches,
  });

  factory StockResponseModel.fromJson(Map<String, dynamic> json) {
    final rawRows = json['rows'];
    final rawBranches = json['branches'];
    return StockResponseModel(
      rows: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map((item) => StockRowModel.fromJson(_asMap(item)))
                .toList(growable: false)
          : const <StockRowModel>[],
      value: _num(json['value']),
      low: _int(json['low']),
      branches: rawBranches is List
          ? rawBranches
                .whereType<Map>()
                .map((item) => StockBranchModel.fromJson(_asMap(item)))
                .toList(growable: false)
          : const <StockBranchModel>[],
    );
  }

  final List<StockRowModel> rows;
  final num value;
  final int low;
  final List<StockBranchModel> branches;
}

class StockRowModel {
  const StockRowModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.unit,
    required this.category,
    required this.qty,
    required this.reorderLevel,
    required this.low,
    required this.costPrice,
    required this.salePrice,
    required this.value,
  });

  factory StockRowModel.fromJson(Map<String, dynamic> json) {
    return StockRowModel(
      id: _str(json['id']),
      name: _str(json['name']),
      sku: _str(json['sku']),
      unit: _str(json['unit']),
      category: _str(json['category']),
      qty: _num(json['qty']),
      reorderLevel: _num(json['reorder_level']),
      low: _bool(json['low']),
      costPrice: _num(json['cost_price']),
      salePrice: _num(json['sale_price']),
      value: _num(json['value']),
    );
  }

  final String id;
  final String name;
  final String sku;
  final String unit;
  final String category;
  final num qty;
  final num reorderLevel;
  final bool low;
  final num costPrice;
  final num salePrice;
  final num value;
}

class StockBranchModel {
  const StockBranchModel({
    required this.id,
    required this.name,
    required this.isMain,
  });

  factory StockBranchModel.fromJson(Map<String, dynamic> json) {
    return StockBranchModel(
      id: _str(json['id']),
      name: _str(json['name']),
      isMain: _bool(json['is_main']),
    );
  }

  final String id;
  final String name;
  final bool isMain;
}

class StockCategoryModel {
  const StockCategoryModel({
    required this.id,
    required this.name,
    required this.active,
    required this.sort,
  });

  factory StockCategoryModel.fromJson(Map<String, dynamic> json) {
    return StockCategoryModel(
      id: _str(json['id']),
      name: _str(json['name']),
      active: _bool(json['active']),
      sort: _int(json['sort']),
    );
  }

  final String id;
  final String name;
  final bool active;
  final int sort;
}

class StockItemModel {
  const StockItemModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.categoryName,
    required this.unit,
    required this.salePrice,
    required this.costPrice,
    required this.taxType,
    required this.reorderLevel,
    required this.forSale,
    required this.useInTreatment,
    required this.active,
    required this.notes,
  });

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    return StockItemModel(
      id: _str(json['id']),
      name: _str(json['name']),
      sku: _str(json['sku']),
      category: _str(json['category']),
      categoryName: _str(json['category_name']),
      unit: _str(json['unit']),
      salePrice: _num(json['sale_price']),
      costPrice: _num(json['cost_price']),
      taxType: _str(json['tax_type']),
      reorderLevel: _num(json['reorder_level']),
      forSale: _bool(json['for_sale']),
      useInTreatment: _bool(json['use_in_treatment']),
      active: _bool(json['active']),
      notes: _str(json['notes']),
    );
  }

  final String id;
  final String name;
  final String sku;
  final String category;
  final String categoryName;
  final String unit;
  final num salePrice;
  final num costPrice;
  final String taxType;
  final num reorderLevel;
  final bool forSale;
  final bool useInTreatment;
  final bool active;
  final String notes;
}

class StockItemDetailModel extends StockItemModel {
  const StockItemDetailModel({
    required super.id,
    required super.name,
    required super.sku,
    required super.category,
    required super.categoryName,
    required super.unit,
    required super.salePrice,
    required super.costPrice,
    required super.taxType,
    required super.reorderLevel,
    required super.forSale,
    required super.useInTreatment,
    required super.active,
    required super.notes,
    required this.levels,
    required this.qty,
  });

  factory StockItemDetailModel.fromJson(Map<String, dynamic> json) {
    final base = StockItemModel.fromJson(json);
    final rawLevels = json['levels'];
    return StockItemDetailModel(
      id: base.id,
      name: base.name,
      sku: base.sku,
      category: base.category,
      categoryName: base.categoryName,
      unit: base.unit,
      salePrice: base.salePrice,
      costPrice: base.costPrice,
      taxType: base.taxType,
      reorderLevel: base.reorderLevel,
      forSale: base.forSale,
      useInTreatment: base.useInTreatment,
      active: base.active,
      notes: base.notes,
      levels: rawLevels is List
          ? List<Object?>.unmodifiable(rawLevels)
          : const <Object?>[],
      qty: _num(json['qty']),
    );
  }

  /// Raw branch levels list — left untyped until a non-empty sample payload is provided.
  final List<Object?> levels;
  final num qty;
}

class StockMovementModel {
  const StockMovementModel({
    required this.id,
    required this.kind,
    required this.kindLabel,
    required this.qty,
    required this.balance,
    required this.unitCost,
    required this.date,
    required this.dateBs,
    required this.branchName,
    required this.reason,
    required this.reasonLabel,
    required this.note,
    required this.reference,
    required this.by,
    required this.createdAt,
  });

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: _str(json['id']),
      kind: _str(json['kind']),
      kindLabel: _str(json['kind_label']),
      qty: _num(json['qty']),
      balance: _num(json['balance']),
      unitCost: _num(json['unit_cost']),
      date: _str(json['date']),
      dateBs: _str(json['date_bs']),
      branchName: _str(json['branch_name']),
      reason: _str(json['reason']),
      reasonLabel: _str(json['reason_label']),
      note: _str(json['note']),
      reference: _str(json['reference']),
      by: _str(json['by']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String kind;
  final String kindLabel;
  final num qty;
  final num balance;
  final num unitCost;
  final String date;
  final String dateBs;
  final String branchName;
  final String reason;
  final String reasonLabel;
  final String note;
  final String reference;
  final String by;
  final String createdAt;
}

class StockSupplierModel {
  const StockSupplierModel({
    required this.id,
    required this.name,
    required this.pan,
    required this.phone,
    required this.address,
    required this.active,
    required this.notes,
    required this.due,
  });

  factory StockSupplierModel.fromJson(Map<String, dynamic> json) {
    return StockSupplierModel(
      id: _str(json['id']),
      name: _str(json['name']),
      pan: _str(json['pan']),
      phone: _str(json['phone']),
      address: _str(json['address']),
      active: _bool(json['active']),
      notes: _str(json['notes']),
      due: _num(json['due']),
    );
  }

  final String id;
  final String name;
  final String pan;
  final String phone;
  final String address;
  final bool active;
  final String notes;
  final num due;
}

class StockPurchasesResponseModel {
  const StockPurchasesResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory StockPurchasesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final nextRaw = json['next'];
    final prevRaw = json['previous'];
    return StockPurchasesResponseModel(
      count: _int(json['count']),
      next: nextRaw is String && nextRaw.trim().isNotEmpty
          ? nextRaw.trim()
          : null,
      previous: prevRaw is String && prevRaw.trim().isNotEmpty
          ? prevRaw.trim()
          : null,
      results: rawResults is List
          ? rawResults
                .whereType<Map>()
                .map((item) => StockPurchaseModel.fromJson(_asMap(item)))
                .toList(growable: false)
          : const <StockPurchaseModel>[],
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<StockPurchaseModel> results;
}

class StockPurchaseModel {
  const StockPurchaseModel({
    required this.id,
    required this.number,
    required this.supplier,
    required this.supplierName,
    required this.branch,
    required this.branchName,
    required this.billNo,
    required this.date,
    required this.dateBs,
    required this.subtotal,
    required this.vat,
    required this.total,
    required this.returned,
    required this.paid,
    required this.due,
    required this.notes,
    required this.createdAt,
  });

  factory StockPurchaseModel.fromJson(Map<String, dynamic> json) {
    return StockPurchaseModel(
      id: _str(json['id']),
      number: _str(json['number']),
      supplier: _str(json['supplier']),
      supplierName: _str(json['supplier_name']),
      branch: _str(json['branch']),
      branchName: _str(json['branch_name']),
      billNo: _str(json['bill_no']),
      date: _str(json['date']),
      dateBs: _str(json['date_bs']),
      subtotal: _num(json['subtotal']),
      vat: _num(json['vat']),
      total: _num(json['total']),
      returned: _num(json['returned']),
      paid: _num(json['paid']),
      due: _num(json['due']),
      notes: _str(json['notes']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String number;
  final String supplier;
  final String supplierName;
  final String branch;
  final String branchName;
  final String billNo;
  final String date;
  final String dateBs;
  final num subtotal;
  final num vat;
  final num total;
  final num returned;
  final num paid;
  final num due;
  final String notes;
  final String createdAt;
}

class StockPurchaseItemModel {
  const StockPurchaseItemModel({
    required this.id,
    required this.item,
    required this.itemName,
    required this.unit,
    required this.qty,
    required this.rate,
    required this.taxType,
    required this.amount,
    required this.vat,
    required this.returnedQty,
  });

  factory StockPurchaseItemModel.fromJson(Map<String, dynamic> json) {
    return StockPurchaseItemModel(
      id: _str(json['id']),
      item: _str(json['item']),
      itemName: _str(json['item_name']),
      unit: _str(json['unit']),
      qty: _num(json['qty']),
      rate: _num(json['rate']),
      taxType: _str(json['tax_type']),
      amount: _num(json['amount']),
      vat: _num(json['vat']),
      returnedQty: _num(json['returned_qty']),
    );
  }

  final String id;
  final String item;
  final String itemName;
  final String unit;
  final num qty;
  final num rate;
  final String taxType;
  final num amount;
  final num vat;
  final num returnedQty;

  num get returnableQty => qty - returnedQty;
}

class StockPurchaseReturnLineModel {
  const StockPurchaseReturnLineModel({
    required this.purchaseItem,
    required this.item,
    required this.qty,
    required this.amount,
  });

  factory StockPurchaseReturnLineModel.fromJson(Map<String, dynamic> json) {
    return StockPurchaseReturnLineModel(
      purchaseItem: _str(json['purchase_item']),
      item: _str(json['item']),
      qty: _num(json['qty']),
      amount: _num(json['amount']),
    );
  }

  final String purchaseItem;
  final String item;
  final num qty;
  final num amount;
}

class StockPurchaseReturnModel {
  const StockPurchaseReturnModel({
    required this.id,
    required this.date,
    required this.dateBs,
    required this.amount,
    required this.reason,
    required this.lines,
    required this.createdAt,
  });

  factory StockPurchaseReturnModel.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'];
    return StockPurchaseReturnModel(
      id: _str(json['id']),
      date: _str(json['date']),
      dateBs: _str(json['date_bs']),
      amount: _num(json['amount']),
      reason: _str(json['reason']),
      lines: rawLines is List
          ? rawLines
                .whereType<Map>()
                .map((e) => StockPurchaseReturnLineModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockPurchaseReturnLineModel>[],
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String date;
  final String dateBs;
  final num amount;
  final String reason;
  final List<StockPurchaseReturnLineModel> lines;
  final String createdAt;
}

class StockSupplierPaymentModel {
  const StockSupplierPaymentModel({
    required this.id,
    required this.amount,
    required this.mode,
    required this.reference,
    required this.dateBs,
    required this.purchase,
    required this.purchaseNumber,
    required this.createdAt,
  });

  factory StockSupplierPaymentModel.fromJson(Map<String, dynamic> json) {
    return StockSupplierPaymentModel(
      id: _str(json['id']),
      amount: _num(json['amount']),
      mode: _str(json['mode']),
      reference: _str(json['reference']),
      dateBs: _str(json['date_bs']),
      purchase: _str(json['purchase']),
      purchaseNumber: _str(json['purchase_number']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final num amount;
  final String mode;
  final String reference;
  final String dateBs;
  final String purchase;
  final String purchaseNumber;
  final String createdAt;
}

class StockPurchaseDetailModel extends StockPurchaseModel {
  const StockPurchaseDetailModel({
    required super.id,
    required super.number,
    required super.supplier,
    required super.supplierName,
    required super.branch,
    required super.branchName,
    required super.billNo,
    required super.date,
    required super.dateBs,
    required super.subtotal,
    required super.vat,
    required super.total,
    required super.returned,
    required super.paid,
    required super.due,
    required super.notes,
    required super.createdAt,
    required this.items,
    required this.returns,
    required this.payments,
  });

  factory StockPurchaseDetailModel.fromJson(Map<String, dynamic> json) {
    final base = StockPurchaseModel.fromJson(json);
    final rawItems = json['items'];
    final rawReturns = json['returns'];
    final rawPayments = json['payments'];
    return StockPurchaseDetailModel(
      id: base.id,
      number: base.number,
      supplier: base.supplier,
      supplierName: base.supplierName,
      branch: base.branch,
      branchName: base.branchName,
      billNo: base.billNo,
      date: base.date,
      dateBs: base.dateBs,
      subtotal: base.subtotal,
      vat: base.vat,
      total: base.total,
      returned: base.returned,
      paid: base.paid,
      due: base.due,
      notes: base.notes,
      createdAt: base.createdAt,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map((e) => StockPurchaseItemModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockPurchaseItemModel>[],
      returns: rawReturns is List
          ? rawReturns
                .whereType<Map>()
                .map((e) => StockPurchaseReturnModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockPurchaseReturnModel>[],
      payments: rawPayments is List
          ? rawPayments
                .whereType<Map>()
                .map((e) => StockSupplierPaymentModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockSupplierPaymentModel>[],
    );
  }

  final List<StockPurchaseItemModel> items;
  final List<StockPurchaseReturnModel> returns;
  final List<StockSupplierPaymentModel> payments;
}

class StockSupplierDetailModel extends StockSupplierModel {
  const StockSupplierDetailModel({
    required super.id,
    required super.name,
    required super.pan,
    required super.phone,
    required super.address,
    required super.active,
    required super.notes,
    required super.due,
    required this.purchases,
    required this.payments,
  });

  factory StockSupplierDetailModel.fromJson(Map<String, dynamic> json) {
    final base = StockSupplierModel.fromJson(json);
    final rawPurchases = json['purchases'];
    final rawPayments = json['payments'];
    return StockSupplierDetailModel(
      id: base.id,
      name: base.name,
      pan: base.pan,
      phone: base.phone,
      address: base.address,
      active: base.active,
      notes: base.notes,
      due: base.due,
      purchases: rawPurchases is List
          ? rawPurchases
                .whereType<Map>()
                .map((e) => StockPurchaseModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockPurchaseModel>[],
      payments: rawPayments is List
          ? rawPayments
                .whereType<Map>()
                .map((e) => StockSupplierPaymentModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <StockSupplierPaymentModel>[],
    );
  }

  final List<StockPurchaseModel> purchases;
  final List<StockSupplierPaymentModel> payments;
}
