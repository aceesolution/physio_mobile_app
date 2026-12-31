import 'package:flutter/foundation.dart';

/// Top-level tabs shown on `StockPage`.
enum StockTab { stock, purchases, suppliers }

/// Pure presentation view model representing an item row on the Stock tab.
@immutable
class StockItemViewModel {
  const StockItemViewModel({
    required this.id,
    required this.name,
    this.sku = '',
    this.categoryName = '',
    this.quantityText = '',
    this.unit = '',
    this.reorderAtText = '',
    this.salePrice,
    this.valueCost,
    this.isLowStock = false,
  });

  final String id;
  final String name;
  final String sku;
  final String categoryName;
  final String quantityText;
  final String unit;
  final String reorderAtText;
  final num? salePrice;
  final num? valueCost;
  final bool isLowStock;
}

/// Pure presentation view model representing a row on the Purchases tab.
@immutable
class StockPurchaseViewModel {
  const StockPurchaseViewModel({
    required this.id,
    required this.purchaseNumber,
    this.supplierBillNo = '',
    this.dateText = '',
    this.supplierName = '',
    this.totalAmount,
    this.dueAmount,
    this.isPaid = false,
  });

  final String id;
  final String purchaseNumber;
  final String supplierBillNo;
  final String dateText;
  final String supplierName;
  final num? totalAmount;
  final num? dueAmount;
  final bool isPaid;
}

/// Pure presentation view model representing a row on the Suppliers tab.
@immutable
class StockSupplierViewModel {
  const StockSupplierViewModel({
    required this.id,
    required this.name,
    this.phone = '',
    this.pan = '',
    this.address = '',
    this.notes = '',
    this.dueAmount,
  });

  final String id;
  final String name;
  final String phone;
  final String pan;
  final String address;
  final String notes;
  final num? dueAmount;
}

/// Form payload emitted by `AddStockItemSheet`.
@immutable
class AddStockItemFormData {
  const AddStockItemFormData({
    required this.name,
    required this.unit,
    required this.salePrice,
    this.sku = '',
    this.categoryId,
    this.taxId,
    this.lowStockAt = 0,
    this.soldToPatients = false,
    this.usedInTreatment = false,
    this.notes = '',
  });

  final String name;
  final String sku;
  final String? categoryId;
  final String unit;
  final num salePrice;
  final String? taxId;
  final int lowStockAt;
  final bool soldToPatients;
  final bool usedInTreatment;
  final String notes;
}

/// Single line item payload inside [NewPurchaseFormData].
@immutable
class NewPurchaseLineFormData {
  const NewPurchaseLineFormData({
    required this.itemId,
    required this.quantity,
    required this.costPerUnit,
  });

  final String itemId;
  final num quantity;
  final num costPerUnit;
}

/// Form payload emitted by `NewPurchaseSheet`.
@immutable
class NewPurchaseFormData {
  const NewPurchaseFormData({
    required this.lines,
    this.supplierId,
    this.supplierBillNo = '',
    this.dateText,
    this.paidNowAmount,
    this.paymentModeId,
    this.paymentReference = '',
  });

  final String? supplierId;
  final String supplierBillNo;
  final String? dateText;
  final List<NewPurchaseLineFormData> lines;
  final num? paidNowAmount;
  final String? paymentModeId;
  final String paymentReference;
}

/// Form payload emitted by `AddSupplierSheet`.
@immutable
class AddSupplierFormData {
  const AddSupplierFormData({
    required this.name,
    this.phone = '',
    this.pan = '',
    this.address = '',
    this.notes = '',
  });

  final String name;
  final String phone;
  final String pan;
  final String address;
  final String notes;
}
