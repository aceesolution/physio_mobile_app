import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

String _str(dynamic value) => value is String ? value.trim() : '';

String? _nullableStr(dynamic value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

double _decimal(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0;
  return 0;
}

@immutable
class InvoiceSummaryModel {
  const InvoiceSummaryModel({
    required this.id,
    required this.number,
    required this.status,
    required this.paymentStatus,
    required this.patient,
    required this.patientName,
    required this.patientCode,
    required this.total,
    required this.paid,
    required this.credited,
    required this.due,
    required this.createdAt,
    this.issuedOn,
  });

  factory InvoiceSummaryModel.fromJson(Map<String, dynamic> json) {
    return InvoiceSummaryModel(
      id: _str(json['id']),
      number: _str(json['number']),
      status: _str(json['status']),
      paymentStatus: _str(json['payment_status']),
      patient: _str(json['patient']),
      patientName: _str(json['patient_name']),
      patientCode: _str(json['patient_code']),
      issuedOn: _nullableStr(json['issued_on']),
      total: _str(json['total']),
      paid: _str(json['paid']),
      credited: _str(json['credited']),
      due: _str(json['due']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String number;
  final String status;
  final String paymentStatus;
  final String patient;
  final String patientName;
  final String patientCode;
  final String? issuedOn;
  final String total;
  final String paid;
  final String credited;
  final String due;
  final String createdAt;

  double get totalAmount => _decimal(total);
  double get paidAmount => _decimal(paid);
  double get dueAmount => _decimal(due);
  bool get hasDue => dueAmount > 0.004;

  String get displayNumber => number.isNotEmpty ? number : 'Draft';

  String get displayStatusLabel {
    final st = status.toLowerCase();
    if (st == 'draft') return 'Draft';
    if (st == 'cancelled') return 'Cancelled';
    return switch (paymentStatus.toLowerCase()) {
      'paid' => 'Paid',
      'partial' => 'Part paid',
      'unpaid' => 'Unpaid',
      'credited' => 'Credited',
      _ => paymentStatus.isNotEmpty
          ? paymentStatus[0].toUpperCase() + paymentStatus.substring(1)
          : (st.isNotEmpty ? st[0].toUpperCase() + st.substring(1) : ''),
    };
  }

  StatusTone get displayStatusTone {
    final st = status.toLowerCase();
    if (st == 'draft') return StatusTone.neutral;
    if (st == 'cancelled') return StatusTone.danger;
    return switch (paymentStatus.toLowerCase()) {
      'paid' => StatusTone.success,
      'partial' => StatusTone.warning,
      'unpaid' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
  }
}

@immutable
class InvoicesResponseModel {
  const InvoicesResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory InvoicesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => InvoiceSummaryModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <InvoiceSummaryModel>[];

    return InvoicesResponseModel(
      count: _int(json['count']),
      next: _nullableStr(json['next']),
      previous: _nullableStr(json['previous']),
      results: results,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<InvoiceSummaryModel> results;

  bool get hasNext => next != null && next!.isNotEmpty;
}

@immutable
class PatientPackageUseModel {
  const PatientPackageUseModel({
    required this.id,
    required this.number,
    required this.usedOn,
    required this.appointment,
    required this.visit,
    required this.createdByName,
  });

  factory PatientPackageUseModel.fromJson(Map<String, dynamic> json) {
    return PatientPackageUseModel(
      id: _str(json['id']),
      number: _int(json['number']),
      usedOn: _str(json['used_on']),
      appointment: _nullableStr(json['appointment']),
      visit: _str(json['visit']),
      createdByName: _str(json['created_by_name']),
    );
  }

  final String id;
  final int number;
  final String usedOn;
  final String? appointment;
  final String visit;
  final String createdByName;
}

@immutable
class PatientPackageModel {
  const PatientPackageModel({
    required this.id,
    required this.patient,
    required this.patientName,
    required this.patientCode,
    required this.name,
    required this.sessions,
    required this.sessionsUsed,
    required this.remaining,
    required this.startsOn,
    required this.expiresOn,
    required this.expiresBs,
    required this.daysLeft,
    required this.state,
    required this.invoice,
    required this.invoiceNumber,
    required this.uses,
  });

  factory PatientPackageModel.fromJson(Map<String, dynamic> json) {
    final rawUses = json['uses'];
    final uses = rawUses is List
        ? rawUses
              .whereType<Map>()
              .map(
                (item) => PatientPackageUseModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <PatientPackageUseModel>[];

    return PatientPackageModel(
      id: _str(json['id']),
      patient: _str(json['patient']),
      patientName: _str(json['patient_name']),
      patientCode: _str(json['patient_code']),
      name: _str(json['name']),
      sessions: _int(json['sessions']),
      sessionsUsed: _int(json['sessions_used']),
      remaining: _int(json['remaining']),
      startsOn: _str(json['starts_on']),
      expiresOn: _str(json['expires_on']),
      expiresBs: _str(json['expires_bs']),
      daysLeft: _int(json['days_left']),
      state: _str(json['state']),
      invoice: _nullableStr(json['invoice']),
      invoiceNumber: _str(json['invoice_number']),
      uses: uses,
    );
  }

  final String id;
  final String patient;
  final String patientName;
  final String patientCode;
  final String name;
  final int sessions;
  final int sessionsUsed;
  final int remaining;
  final String startsOn;
  final String expiresOn;
  final String expiresBs;
  final int daysLeft;
  final String state;
  final String? invoice;
  final String invoiceNumber;
  final List<PatientPackageUseModel> uses;

  String get leftText => '$remaining/$sessions';
}

@immutable
class InvoiceItemModel {
  const InvoiceItemModel({
    required this.id,
    required this.description,
    required this.qty,
    required this.rate,
    required this.discount,
    required this.taxType,
    required this.amount,
    required this.vat,
    this.service,
    this.package,
    this.product,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: _str(json['id']),
      service: _nullableStr(json['service']),
      package: _nullableStr(json['package']),
      product: _nullableStr(json['product']),
      description: _str(json['description']),
      qty: _str(json['qty']),
      rate: _str(json['rate']),
      discount: _str(json['discount']),
      taxType: _str(json['tax_type']),
      amount: _str(json['amount']),
      vat: _str(json['vat']),
    );
  }

  final String id;
  final String? service;
  final String? package;
  final String? product;
  final String description;
  final String qty;
  final String rate;
  final String discount;
  final String taxType;
  final String amount;
  final String vat;

  double get qtyValue => _decimal(qty);
  double get rateValue => _decimal(rate);
  double get discountValue => _decimal(discount);
  double get amountValue => _decimal(amount);
}

@immutable
class InvoicePaymentModel {
  const InvoicePaymentModel({
    required this.id,
    required this.invoice,
    required this.invoiceNumber,
    required this.amount,
    required this.mode,
    required this.modeLabel,
    required this.reference,
    required this.receivedOn,
    required this.receivedAt,
    required this.receivedByName,
    required this.receiptNumber,
    this.creditNote,
  });

  factory InvoicePaymentModel.fromJson(Map<String, dynamic> json) {
    return InvoicePaymentModel(
      id: _str(json['id']),
      invoice: _str(json['invoice']),
      invoiceNumber: _str(json['invoice_number']),
      amount: _str(json['amount']),
      mode: _str(json['mode']),
      modeLabel: _str(json['mode_label']),
      reference: _str(json['reference']),
      receivedOn: _str(json['received_on']),
      receivedAt: _str(json['received_at']),
      receivedByName: _str(json['received_by_name']),
      creditNote: _nullableStr(json['credit_note']),
      receiptNumber: _str(json['receipt_number']),
    );
  }

  final String id;
  final String invoice;
  final String invoiceNumber;
  final String amount;
  final String mode;
  final String modeLabel;
  final String reference;
  final String receivedOn;
  final String receivedAt;
  final String receivedByName;
  final String? creditNote;
  final String receiptNumber;

  double get amountValue => _decimal(amount);
}

@immutable
class InvoiceDetailModel {
  const InvoiceDetailModel({
    required this.id,
    required this.number,
    required this.status,
    required this.paymentStatus,
    required this.patient,
    required this.patientName,
    required this.patientCode,
    required this.total,
    required this.paid,
    required this.credited,
    required this.due,
    required this.createdAt,
    required this.fiscalYear,
    required this.patientPhone,
    required this.patientAddress,
    required this.branch,
    required this.branchName,
    required this.priceCategoryName,
    required this.categoryName,
    required this.buyerName,
    required this.buyerPan,
    required this.buyerAddress,
    required this.manualDiscountType,
    required this.manualDiscountValue,
    required this.discountReason,
    required this.discountApprovedByName,
    required this.subtotal,
    required this.discount,
    required this.taxableAmount,
    required this.nonTaxableAmount,
    required this.vat,
    required this.issuedBs,
    required this.issuedByName,
    required this.printCount,
    required this.notes,
    required this.totalInWords,
    required this.totalInWordsNe,
    required this.packageSession,
    required this.pdfReady,
    required this.items,
    required this.payments,
    this.issuedOn,
    this.appointment,
    this.priceCategory,
    this.issuedAt,
  });

  factory InvoiceDetailModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) => InvoiceItemModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <InvoiceItemModel>[];

    final rawPayments = json['payments'];
    final payments = rawPayments is List
        ? rawPayments
              .whereType<Map>()
              .map(
                (item) => InvoicePaymentModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <InvoicePaymentModel>[];

    return InvoiceDetailModel(
      id: _str(json['id']),
      number: _str(json['number']),
      status: _str(json['status']),
      paymentStatus: _str(json['payment_status']),
      patient: _str(json['patient']),
      patientName: _str(json['patient_name']),
      patientCode: _str(json['patient_code']),
      issuedOn: _nullableStr(json['issued_on']),
      total: _str(json['total']),
      paid: _str(json['paid']),
      credited: _str(json['credited']),
      due: _str(json['due']),
      createdAt: _str(json['created_at']),
      fiscalYear: _str(json['fiscal_year']),
      patientPhone: _str(json['patient_phone']),
      patientAddress: _str(json['patient_address']),
      branch: _str(json['branch']),
      branchName: _str(json['branch_name']),
      appointment: _nullableStr(json['appointment']),
      priceCategory: _nullableStr(json['price_category']),
      priceCategoryName: _str(json['price_category_name']),
      categoryName: _str(json['category_name']),
      buyerName: _str(json['buyer_name']),
      buyerPan: _str(json['buyer_pan']),
      buyerAddress: _str(json['buyer_address']),
      manualDiscountType: _str(json['manual_discount_type']),
      manualDiscountValue: _str(json['manual_discount_value']),
      discountReason: _str(json['discount_reason']),
      discountApprovedByName: _str(json['discount_approved_by_name']),
      subtotal: _str(json['subtotal']),
      discount: _str(json['discount']),
      taxableAmount: _str(json['taxable_amount']),
      nonTaxableAmount: _str(json['non_taxable_amount']),
      vat: _str(json['vat']),
      issuedAt: _nullableStr(json['issued_at']),
      issuedBs: _str(json['issued_bs']),
      issuedByName: _str(json['issued_by_name']),
      printCount: _int(json['print_count']),
      notes: _str(json['notes']),
      totalInWords: _str(json['total_in_words']),
      totalInWordsNe: _str(json['total_in_words_ne']),
      packageSession: _str(json['package_session']),
      pdfReady: json['pdf_ready'] == true,
      items: items,
      payments: payments,
    );
  }

  final String id;
  final String number;
  final String status;
  final String paymentStatus;
  final String patient;
  final String patientName;
  final String patientCode;
  final String? issuedOn;
  final String total;
  final String paid;
  final String credited;
  final String due;
  final String createdAt;
  final String fiscalYear;
  final String patientPhone;
  final String patientAddress;
  final String branch;
  final String branchName;
  final String? appointment;
  final String? priceCategory;
  final String priceCategoryName;
  final String categoryName;
  final String buyerName;
  final String buyerPan;
  final String buyerAddress;
  final String manualDiscountType;
  final String manualDiscountValue;
  final String discountReason;
  final String discountApprovedByName;
  final String subtotal;
  final String discount;
  final String taxableAmount;
  final String nonTaxableAmount;
  final String vat;
  final String? issuedAt;
  final String issuedBs;
  final String issuedByName;
  final int printCount;
  final String notes;
  final String totalInWords;
  final String totalInWordsNe;
  final String packageSession;
  final bool pdfReady;
  final List<InvoiceItemModel> items;
  final List<InvoicePaymentModel> payments;

  bool get isDraft => status.toLowerCase() == 'draft';
  double get totalAmount => _decimal(total);
  double get paidAmount => _decimal(paid);
  double get dueAmount => _decimal(due);
  double get subtotalAmount => _decimal(subtotal);
  double get discountAmount => _decimal(discount);
  double get taxableAmountValue => _decimal(taxableAmount);
  double get nonTaxableAmountValue => _decimal(nonTaxableAmount);
  double get vatAmount => _decimal(vat);
  bool get isFullyPaid => !isDraft && dueAmount <= 0.004;

  String get displayNumber => number.isNotEmpty ? number : 'Draft';

  String get displayStatusLabel {
    final st = status.toLowerCase();
    if (st == 'draft') return 'Draft';
    if (st == 'cancelled') return 'Cancelled';
    return switch (paymentStatus.toLowerCase()) {
      'paid' => 'Paid',
      'partial' => 'Part paid',
      'unpaid' => 'Unpaid',
      'credited' => 'Credited',
      _ => paymentStatus.isNotEmpty
          ? paymentStatus[0].toUpperCase() + paymentStatus.substring(1)
          : st,
    };
  }

  StatusTone get displayStatusTone {
    final st = status.toLowerCase();
    if (st == 'draft') return StatusTone.neutral;
    if (st == 'cancelled') return StatusTone.danger;
    return switch (paymentStatus.toLowerCase()) {
      'paid' => StatusTone.success,
      'partial' => StatusTone.warning,
      'unpaid' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
  }
}

@immutable
class BillingServiceModel {
  const BillingServiceModel({
    required this.id,
    required this.name,
    required this.code,
    required this.price,
    required this.taxType,
    required this.appointmentKind,
    required this.active,
    required this.showOnWebsite,
    required this.sort,
  });

  factory BillingServiceModel.fromJson(Map<String, dynamic> json) {
    return BillingServiceModel(
      id: _str(json['id']),
      name: _str(json['name']),
      code: _str(json['code']),
      price: _str(json['price']),
      taxType: _str(json['tax_type']),
      appointmentKind: _str(json['appointment_kind']),
      active: json['active'] == true,
      showOnWebsite: json['show_on_website'] == true,
      sort: _int(json['sort']),
    );
  }

  final String id;
  final String name;
  final String code;
  final String price;
  final String taxType;
  final String appointmentKind;
  final bool active;
  final bool showOnWebsite;
  final int sort;
}

@immutable
class BillingPriceCategoryModel {
  const BillingPriceCategoryModel({
    required this.id,
    required this.name,
    required this.discountType,
    required this.discountValue,
    required this.isDefault,
    required this.forSeniors,
    required this.active,
  });

  factory BillingPriceCategoryModel.fromJson(Map<String, dynamic> json) {
    return BillingPriceCategoryModel(
      id: _str(json['id']),
      name: _str(json['name']),
      discountType: _str(json['discount_type']),
      discountValue: _str(json['discount_value']),
      isDefault: json['is_default'] == true,
      forSeniors: json['for_seniors'] == true,
      active: json['active'] == true,
    );
  }

  final String id;
  final String name;
  final String discountType;
  final String discountValue;
  final bool isDefault;
  final bool forSeniors;
  final bool active;
}

@immutable
class BillingPackageOptionModel {
  const BillingPackageOptionModel({
    required this.id,
    required this.name,
    required this.service,
    required this.serviceName,
    required this.sessions,
    required this.price,
    required this.validityDays,
    required this.active,
    required this.showOnWebsite,
    required this.sort,
  });

  factory BillingPackageOptionModel.fromJson(Map<String, dynamic> json) {
    return BillingPackageOptionModel(
      id: _str(json['id']),
      name: _str(json['name']),
      service: _str(json['service']),
      serviceName: _str(json['service_name']),
      sessions: _int(json['sessions']),
      price: _str(json['price']),
      validityDays: _int(json['validity_days']),
      active: json['active'] == true,
      showOnWebsite: json['show_on_website'] == true,
      sort: _int(json['sort']),
    );
  }

  final String id;
  final String name;
  final String service;
  final String serviceName;
  final int sessions;
  final String price;
  final int validityDays;
  final bool active;
  final bool showOnWebsite;
  final int sort;
}

@immutable
class BillingSellableItemModel {
  const BillingSellableItemModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.salePrice,
    required this.taxType,
    required this.qty,
  });

  factory BillingSellableItemModel.fromJson(Map<String, dynamic> json) {
    return BillingSellableItemModel(
      id: _str(json['id']),
      name: _str(json['name']),
      unit: _str(json['unit']),
      salePrice: _str(json['sale_price']),
      taxType: _str(json['tax_type']),
      qty: _str(json['qty']),
    );
  }

  final String id;
  final String name;
  final String unit;
  final String salePrice;
  final String taxType;
  final String qty;
}

@immutable
class PatientBillingSummaryModel {
  const PatientBillingSummaryModel({
    required this.due,
    required this.invoiceCount,
    required this.priceCategory,
    required this.priceCategoryName,
    required this.categoryIsSet,
    required this.advance,
    required this.recent,
    required this.packages,
  });

  factory PatientBillingSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawRecent = json['recent'];
    final recent = rawRecent is List
        ? rawRecent
              .whereType<Map>()
              .map(
                (item) => InvoiceSummaryModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <InvoiceSummaryModel>[];

    final rawPackages = json['packages'];
    final packages = rawPackages is List
        ? rawPackages
              .whereType<Map>()
              .map(
                (item) => PatientPackageModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <PatientPackageModel>[];

    return PatientBillingSummaryModel(
      due: _str(json['due']),
      invoiceCount: _int(json['invoice_count']),
      priceCategory: _nullableStr(json['price_category']),
      priceCategoryName: _str(json['price_category_name']),
      categoryIsSet: json['category_is_set'] == true,
      advance: _str(json['advance']),
      recent: recent,
      packages: packages,
    );
  }

  final String due;
  final int invoiceCount;
  final String? priceCategory;
  final String priceCategoryName;
  final bool categoryIsSet;
  final String advance;
  final List<InvoiceSummaryModel> recent;
  final List<PatientPackageModel> packages;
}

/// Typed draft line payload used strictly as an argument to `PATCH /invoices/{id}`.
@immutable
class DraftLineInput {
  const DraftLineInput({
    this.serviceId,
    this.packageId,
    this.productId,
    this.description = '',
    this.qty = '1.00',
    this.rate,
    this.taxType = 'exempt',
  });

  final String? serviceId;
  final String? packageId;
  final String? productId;
  final String description;
  final String qty;
  final String? rate;
  final String taxType;
}

/// Typed payment input used strictly as an argument to `POST /invoices/{id}/issue`.
@immutable
class InvoicePaymentInput {
  const InvoicePaymentInput({
    required this.amount,
    required this.mode,
    this.reference = '',
  });

  final String amount;
  final String mode;
  final String reference;
}

