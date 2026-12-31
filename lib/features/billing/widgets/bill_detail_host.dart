import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../data/billing_api_service.dart';
import '../data/billing_model.dart';
import '../data/billing_view_models.dart';
import '../pages/bill_detail_page.dart';

class BillDetailHost extends StatefulWidget {
  const BillDetailHost({
    required this.invoiceId,
    this.initialDetail,
    this.apiService,
    super.key,
  });

  final String invoiceId;
  final InvoiceDetailModel? initialDetail;
  final BillingApiService? apiService;

  @override
  State<BillDetailHost> createState() => _BillDetailHostState();
}

class _BillDetailHostState extends State<BillDetailHost> {
  late final BillingApiService _apiService;
  InvoiceDetailModel? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? BillingApiService();
    if (widget.initialDetail != null) {
      _detail = widget.initialDetail;
      _isLoading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetched = await _apiService.fetchInvoiceDetail(widget.invoiceId);
      if (!mounted) return;
      setState(() {
        _detail = fetched;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load bill detail.';
      });
    }
  }

  BillingBillDetail _mapDetail(InvoiceDetailModel d) {
    final dateBs = d.issuedBs.isNotEmpty
        ? '${d.issuedBs} BS'
        : (NepaliDateHelper.formatAdStringAsBsIso(d.issuedOn ?? d.createdAt) !=
                  null
              ? '${NepaliDateHelper.formatAdStringAsBsIso(d.issuedOn ?? d.createdAt)} BS'
              : '');

    final metaParts = <String>[
      if (dateBs.isNotEmpty) dateBs,
      if (d.fiscalYear.isNotEmpty) 'FY ${d.fiscalYear}',
      if (d.issuedByName.isNotEmpty) 'by ${d.issuedByName}',
    ];

    final summaryRows = <BillingSummaryRow>[
      BillingSummaryRow(
        label: 'Subtotal',
        value: Money.format(d.subtotalAmount),
      ),
      if (d.discountAmount > 0.004)
        BillingSummaryRow(
          label: d.categoryName.isNotEmpty
              ? 'Discount (${d.categoryName})'
              : (d.priceCategoryName.isNotEmpty
                    ? 'Discount (${d.priceCategoryName})'
                    : 'Discount'),
          value: '-${Money.format(d.discountAmount)}',
          isNegative: true,
        ),
      if (d.nonTaxableAmountValue > 0.004)
        BillingSummaryRow(
          label: 'Non-taxable',
          value: Money.format(d.nonTaxableAmountValue),
        ),
      if (d.taxableAmountValue > 0.004)
        BillingSummaryRow(
          label: 'Taxable',
          value: Money.format(d.taxableAmountValue),
        ),
      if (d.vatAmount > 0.004)
        BillingSummaryRow(
          label: 'VAT',
          value: Money.format(d.vatAmount),
        ),
    ];

    final items = d.items
        .map(
          (line) => BillingLineItem(
            id: line.id,
            name: line.description,
            qtyText: _cleanDecimal(line.qty),
            rateText: Money.format(line.rateValue),
            discountText: line.discountValue > 0.004
                ? Money.format(line.discountValue)
                : '',
            amountText: Money.format(line.amountValue),
          ),
        )
        .toList(growable: false);

    final payments = d.payments
        .map((p) {
          final payBs = NepaliDateHelper.formatAdStringAsBsIso(p.receivedOn);
          final meta = <String>[
            if (payBs != null && payBs.isNotEmpty) '$payBs BS',
            if (p.receivedByName.isNotEmpty) p.receivedByName,
            if (p.reference.isNotEmpty) p.reference,
          ].join(' · ');
          return BillingPaymentItem(
            id: p.id,
            modeLabel: p.modeLabel.isNotEmpty ? p.modeLabel : p.mode,
            metaText: meta,
            amountText: Money.format(p.amountValue),
          );
        })
        .toList(growable: false);

    return BillingBillDetail(
      id: d.id,
      invoiceNumber: d.displayNumber,
      statusLabel: d.displayStatusLabel,
      statusTone: d.displayStatusTone,
      patientName: d.patientName,
      patientCode: d.patientCode,
      patientPhone: d.patientPhone,
      metaText: metaParts.join(' · '),
      items: items,
      payments: payments,
      summaryRows: summaryRows,
      totalText: Money.format(d.totalAmount),
      paidText: Money.format(d.paidAmount),
      balanceLabel: d.isFullyPaid ? 'Fully paid' : 'Balance due',
      balanceText: Money.format(d.dueAmount),
      isFullyPaid: d.isFullyPaid,
      amountInWords: d.totalInWords,
    );
  }

  String _cleanDecimal(String raw) {
    final parsed = double.tryParse(raw);
    if (parsed == null) return raw;
    return parsed == parsed.roundToDouble()
        ? parsed.toInt().toString()
        : parsed.toString();
  }

  @override
  Widget build(BuildContext context) {
    return BillDetailPage(
      detail: _detail != null ? _mapDetail(_detail!) : null,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _load,
    );
  }
}
