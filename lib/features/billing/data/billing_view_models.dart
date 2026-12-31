import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

/// Tabs shown on `BillingPage`.
enum BillingTab {
  today('Today'),
  dues('Dues'),
  drafts('Drafts'),
  all('All'),
  packages('Packages');

  const BillingTab(this.label);

  final String label;
}

/// Pure presentation view model for a single bill row on `BillingPage`.
@immutable
class BillingBillItem {
  const BillingBillItem({
    required this.id,
    required this.billNumber,
    required this.patientName,
    required this.totalText,
    required this.statusLabel,
    this.dateText = '',
    this.patientCode = '',
    this.dueText = '',
    this.hasDue = false,
    this.statusTone = StatusTone.neutral,
  });

  final String id;
  final String billNumber;
  final String dateText;
  final String patientName;
  final String patientCode;
  final String totalText;
  final String dueText;
  final bool hasDue;
  final String statusLabel;
  final StatusTone statusTone;
}

/// Pure presentation view model for an active patient package on `BillingPage`.
@immutable
class BillingPackageItem {
  const BillingPackageItem({
    required this.id,
    required this.patientName,
    required this.packageName,
    required this.leftText,
    this.patientCode = '',
    this.validTillText = '',
    this.progress,
  });

  final String id;
  final String patientName;
  final String patientCode;
  final String packageName;
  final String leftText;
  final String validTillText;
  final double? progress;
}

/// Pure presentation view model for a single line item on `BillDetailPage` or `NewBillPage`.
@immutable
class BillingLineItem {
  const BillingLineItem({
    required this.id,
    required this.name,
    required this.qtyText,
    required this.rateText,
    required this.amountText,
    this.discountText = '',
  });

  final String id;
  final String name;
  final String qtyText;
  final String rateText;
  final String discountText;
  final String amountText;
}

/// Pure presentation view model for a recorded payment on `BillDetailPage`.
@immutable
class BillingPaymentItem {
  const BillingPaymentItem({
    required this.id,
    required this.modeLabel,
    required this.amountText,
    this.metaText = '',
  });

  final String id;
  final String modeLabel;
  final String metaText;
  final String amountText;
}

/// Pure presentation summary row shown in the totals card on `BillDetailPage`.
@immutable
class BillingSummaryRow {
  const BillingSummaryRow({
    required this.label,
    required this.value,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final bool isNegative;
}

/// Pure presentation draft payment split row on `NewBillPage`.
@immutable
class NewBillPaymentDraft {
  const NewBillPaymentDraft({
    required this.id,
    this.modeId,
    this.amountText = '',
  });

  final String id;
  final String? modeId;
  final String amountText;
}

/// Pure presentation view model for `BillDetailPage`.
@immutable
class BillingBillDetail {
  const BillingBillDetail({
    required this.id,
    required this.invoiceNumber,
    required this.statusLabel,
    required this.patientName,
    required this.totalText,
    this.statusTone = StatusTone.neutral,
    this.patientCode = '',
    this.patientPhone = '',
    this.metaText = '',
    this.items = const <BillingLineItem>[],
    this.payments = const <BillingPaymentItem>[],
    this.summaryRows = const <BillingSummaryRow>[],
    this.paidText = '',
    this.balanceLabel = '',
    this.balanceText = '',
    this.isFullyPaid = false,
    this.amountInWords = '',
  });

  final String id;
  final String invoiceNumber;
  final String statusLabel;
  final StatusTone statusTone;
  final String patientName;
  final String totalText;
  final String patientCode;
  final String patientPhone;
  final String metaText;
  final List<BillingLineItem> items;
  final List<BillingPaymentItem> payments;
  final List<BillingSummaryRow> summaryRows;
  final String paidText;
  final String balanceLabel;
  final String balanceText;
  final bool isFullyPaid;
  final String amountInWords;
}
