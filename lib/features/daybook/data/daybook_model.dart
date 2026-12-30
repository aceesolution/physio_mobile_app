num _parseNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim()) ?? 0;
  return 0;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String _parseStr(dynamic value) => value is String ? value.trim() : '';

bool _parseBool(dynamic value) => value is bool ? value : false;

String? _parseNullableStr(dynamic value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

Map<String, int> _parseDenominations(dynamic value) {
  if (value is! Map) return const <String, int>{};
  final result = <String, int>{};
  for (final entry in value.entries) {
    final key = entry.key.toString().trim();
    if (key.isEmpty) continue;
    result[key] = _parseInt(entry.value);
  }
  return Map<String, int>.unmodifiable(result);
}

Map<String, dynamic> _asJsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const <String, dynamic>{};
}

class DayBookResponseModel {
  const DayBookResponseModel({
    required this.date,
    required this.dateBs,
    required this.weekday,
    required this.rows,
    required this.totals,
    required this.priceShown,
    required this.collected,
    required this.collectedTotal,
    required this.duesCollected,
    required this.otherReceipts,
    required this.expenses,
    required this.expensesTotal,
    required this.closings,
    required this.today,
    required this.options,
  });

  factory DayBookResponseModel.fromJson(Map<String, dynamic> json) {
    final rawRows = json['rows'];
    final rawOtherReceipts = json['other_receipts'];
    final rawExpenses = json['expenses'];
    final rawClosings = json['closings'];

    return DayBookResponseModel(
      date: _parseStr(json['date']),
      dateBs: _parseStr(json['date_bs']),
      weekday: _parseStr(json['weekday']),
      rows: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map((e) => DayBookRowModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookRowModel>[],
      totals: DayBookTotalsModel.fromJson(_asJsonMap(json['totals'])),
      priceShown: _parseStr(json['price_shown']),
      collected: DayBookCollectedModel.fromJson(_asJsonMap(json['collected'])),
      collectedTotal: _parseNum(json['collected_total']),
      duesCollected: _parseNum(json['dues_collected']),
      otherReceipts: rawOtherReceipts is List
          ? List<Object?>.unmodifiable(rawOtherReceipts)
          : const [],
      expenses: rawExpenses is List
          ? List<Object?>.unmodifiable(rawExpenses)
          : const [],
      expensesTotal: _parseNum(json['expenses_total']),
      closings: rawClosings is List
          ? rawClosings
                .whereType<Map>()
                .map((e) => DayBookClosingSummaryModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookClosingSummaryModel>[],
      today: _parseStr(json['today']),
      options: DayBookOptionsModel.fromJson(_asJsonMap(json['options'])),
    );
  }

  final String date;
  final String dateBs;
  final String weekday;

  final List<DayBookRowModel> rows;
  final DayBookTotalsModel totals;
  final String priceShown;
  final DayBookCollectedModel collected;
  final num collectedTotal;
  final num duesCollected;

  /// Raw other receipts list — left untyped until a non-empty sample payload is provided.
  final List<Object?> otherReceipts;

  /// Raw expenses list — left untyped until a non-empty sample payload is provided.
  final List<Object?> expenses;
  final num expensesTotal;
  final List<DayBookClosingSummaryModel> closings;
  final String today;
  final DayBookOptionsModel options;
}

class DayBookRowSessionsModel {
  const DayBookRowSessionsModel({
    required this.done,
    required this.source,
    this.total,
  });

  factory DayBookRowSessionsModel.fromJson(Map<String, dynamic> json) {
    final rawOf = json['of'];
    return DayBookRowSessionsModel(
      done: _parseInt(json['done']),
      total: rawOf == null ? null : _parseInt(rawOf),
      source: _parseStr(json['source']),
    );
  }

  final int done;
  final int? total;
  final String source;
}

class DayBookRowModel {
  const DayBookRowModel({
    required this.sn,
    required this.patient,
    required this.patientCode,
    required this.patientName,
    required this.phone,
    required this.isNew,
    required this.physio,
    required this.appointment,
    required this.service,
    required this.invoiceNumber,
    required this.invoiceStatus,
    required this.amount,
    required this.discount,
    required this.net,
    required this.paid,
    required this.due,
    required this.price,
    required this.modes,
    required this.sessions,
    required this.priceSource,
    required this.canUndo,
    this.invoice,
  });

  factory DayBookRowModel.fromJson(Map<String, dynamic> json) {
    final rawModes = json['modes'];
    return DayBookRowModel(
      sn: _parseInt(json['sn']),
      patient: _parseStr(json['patient']),
      patientCode: _parseStr(json['patient_code']),
      patientName: _parseStr(json['patient_name']),
      phone: _parseStr(json['phone']),
      isNew: _parseBool(json['new']),
      physio: _parseStr(json['physio']),
      appointment: _parseStr(json['appointment']),
      service: _parseStr(json['service']),
      invoice: _parseNullableStr(json['invoice']),
      invoiceNumber: _parseStr(json['invoice_number']),
      invoiceStatus: _parseStr(json['invoice_status']),
      amount: _parseNum(json['amount']),
      discount: _parseNum(json['discount']),
      net: _parseNum(json['net']),
      paid: _parseNum(json['paid']),
      due: _parseNum(json['due']),
      price: _parseNum(json['price']),
      modes: rawModes is List
          ? rawModes
                .map((m) => m.toString().trim())
                .where((m) => m.isNotEmpty)
                .toList(growable: false)
          : const <String>[],
      sessions: DayBookRowSessionsModel.fromJson(_asJsonMap(json['sessions'])),
      priceSource: _parseStr(json['price_source']),
      canUndo: _parseBool(json['can_undo']),
    );
  }

  final int sn;
  final String patient;
  final String patientCode;
  final String patientName;
  final String phone;
  final bool isNew;
  final String physio;
  final String appointment;
  final String service;
  final String? invoice;
  final String invoiceNumber;
  final String invoiceStatus;
  final num amount;
  final num discount;
  final num net;
  final num paid;
  final num due;
  final num price;
  final List<String> modes;
  final DayBookRowSessionsModel sessions;
  final String priceSource;
  final bool canUndo;
}

class DayBookTotalsModel {
  const DayBookTotalsModel({
    required this.patients,
    required this.newCount,
    required this.oldCount,
    required this.amount,
    required this.discount,
    required this.net,
    required this.paid,
    required this.due,
    required this.price,
  });

  factory DayBookTotalsModel.fromJson(Map<String, dynamic> json) {
    return DayBookTotalsModel(
      patients: _parseInt(json['patients']),
      newCount: _parseInt(json['new']),
      oldCount: _parseInt(json['old']),
      amount: _parseNum(json['amount']),
      discount: _parseNum(json['discount']),
      net: _parseNum(json['net']),
      paid: _parseNum(json['paid']),
      due: _parseNum(json['due']),
      price: _parseNum(json['price']),
    );
  }

  final int patients;
  final int newCount;
  final int oldCount;
  final num amount;
  final num discount;
  final num net;
  final num paid;
  final num due;
  final num price;
}

class DayBookCollectedModel {
  const DayBookCollectedModel({
    required this.cash,
    required this.esewa,
    required this.khalti,
    required this.fonepay,
    required this.bank,
    required this.card,
  });

  factory DayBookCollectedModel.fromJson(Map<String, dynamic> json) {
    return DayBookCollectedModel(
      cash: _parseNum(json['cash']),
      esewa: _parseNum(json['esewa']),
      khalti: _parseNum(json['khalti']),
      fonepay: _parseNum(json['fonepay']),
      bank: _parseNum(json['bank']),
      card: _parseNum(json['card']),
    );
  }

  final num cash;
  final num esewa;
  final num khalti;
  final num fonepay;
  final num bank;
  final num card;
}

class DayBookClosingSummaryModel {
  const DayBookClosingSummaryModel({
    required this.branch,
    required this.branchName,
    required this.expectedCash,
    required this.cashExpenses,
    required this.closing,
    required this.changedSinceClosing,
  });

  factory DayBookClosingSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawClosing = json['closing'];
    return DayBookClosingSummaryModel(
      branch: _parseStr(json['branch']),
      branchName: _parseStr(json['branch_name']),
      expectedCash: _parseNum(json['expected_cash']),
      cashExpenses: _parseNum(json['cash_expenses']),
      closing: rawClosing is Map
          ? DayBookClosingRecordModel.fromJson(_asJsonMap(rawClosing))
          : null,
      changedSinceClosing: _parseBool(json['changed_since_closing']),
    );
  }

  final String branch;
  final String branchName;
  final num expectedCash;
  final num cashExpenses;
  final DayBookClosingRecordModel? closing;
  final bool changedSinceClosing;
}

class DayBookClosingRecordModel {
  const DayBookClosingRecordModel({
    required this.id,
    required this.date,
    required this.dateBs,
    required this.branch,
    required this.branchName,
    required this.status,
    required this.collected,
    required this.cashExpenses,
    required this.expectedCash,
    required this.countedCash,
    required this.denominations,
    required this.difference,
    required this.note,
    required this.closedByName,
    required this.closedAt,
    required this.reopenedByName,
    required this.reopenReason,
    this.reopenedAt,
  });

  factory DayBookClosingRecordModel.fromJson(Map<String, dynamic> json) {
    return DayBookClosingRecordModel(
      id: _parseStr(json['id']),
      date: _parseStr(json['date']),
      dateBs: _parseStr(json['date_bs']),
      branch: _parseStr(json['branch']),
      branchName: _parseStr(json['branch_name']),
      status: _parseStr(json['status']),
      collected: DayBookCollectedModel.fromJson(_asJsonMap(json['collected'])),
      cashExpenses: _parseNum(json['cash_expenses']),
      expectedCash: _parseNum(json['expected_cash']),
      countedCash: _parseNum(json['counted_cash']),
      denominations: _parseDenominations(json['denominations']),
      difference: _parseNum(json['difference']),
      note: _parseStr(json['note']),
      closedByName: _parseStr(json['closed_by_name']),
      closedAt: _parseStr(json['closed_at']),
      reopenedByName: _parseStr(json['reopened_by_name']),
      reopenedAt: _parseNullableStr(json['reopened_at']),
      reopenReason: _parseStr(json['reopen_reason']),
    );
  }

  final String id;
  final String date;
  final String dateBs;
  final String branch;
  final String branchName;
  final String status;
  final DayBookCollectedModel collected;
  final num cashExpenses;
  final num expectedCash;
  final num countedCash;
  final Map<String, int> denominations;
  final num difference;
  final String note;
  final String closedByName;
  final String closedAt;
  final String reopenedByName;
  final String? reopenedAt;
  final String reopenReason;
}

class DayBookOptionsModel {
  const DayBookOptionsModel({required this.branches, required this.physios});

  factory DayBookOptionsModel.fromJson(Map<String, dynamic> json) {
    final rawBranches = json['branches'];
    final rawPhysios = json['physios'];

    return DayBookOptionsModel(
      branches: rawBranches is List
          ? rawBranches
                .whereType<Map>()
                .map((e) => DayBookBranchOptionModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookBranchOptionModel>[],
      physios: rawPhysios is List
          ? rawPhysios
                .whereType<Map>()
                .map((e) => DayBookPhysioOptionModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookPhysioOptionModel>[],
    );
  }

  final List<DayBookBranchOptionModel> branches;
  final List<DayBookPhysioOptionModel> physios;
}

class DayBookBranchOptionModel {
  const DayBookBranchOptionModel({required this.id, required this.name});

  factory DayBookBranchOptionModel.fromJson(Map<String, dynamic> json) {
    return DayBookBranchOptionModel(
      id: _parseStr(json['id']),
      name: _parseStr(json['name']),
    );
  }

  final String id;
  final String name;
}

class DayBookPhysioOptionModel {
  const DayBookPhysioOptionModel({required this.id, required this.name});

  factory DayBookPhysioOptionModel.fromJson(Map<String, dynamic> json) {
    return DayBookPhysioOptionModel(
      id: _parseStr(json['id']),
      name: _parseStr(json['name']),
    );
  }

  final String id;
  final String name;
}

class DayBookMonthResponseModel {
  const DayBookMonthResponseModel({
    required this.year,
    required this.month,
    required this.monthName,
    required this.from,
    required this.to,
    required this.days,
    required this.totals,
    required this.expensesByCategory,
  });

  factory DayBookMonthResponseModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final rawByCategory = json['expenses_by_category'];

    return DayBookMonthResponseModel(
      year: _parseInt(json['year']),
      month: _parseInt(json['month']),
      monthName: _parseStr(json['month_name']),
      from: _parseStr(json['from']),
      to: _parseStr(json['to']),
      days: rawDays is List
          ? rawDays
                .whereType<Map>()
                .map((e) => DayBookMonthDayModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookMonthDayModel>[],
      totals: DayBookMonthTotalsModel.fromJson(_asJsonMap(json['totals'])),
      expensesByCategory: rawByCategory is List
          ? rawByCategory
                .whereType<Map>()
                .map(
                  (e) =>
                      DayBookExpenseCategoryTotalModel.fromJson(_asJsonMap(e)),
                )
                .toList(growable: false)
          : const <DayBookExpenseCategoryTotalModel>[],
    );
  }

  final int year;
  final int month;
  final String monthName;
  final String from;
  final String to;
  final List<DayBookMonthDayModel> days;
  final DayBookMonthTotalsModel totals;
  final List<DayBookExpenseCategoryTotalModel> expensesByCategory;
}

class DayBookMonthDayModel {
  const DayBookMonthDayModel({
    required this.date,
    required this.dateBs,
    required this.weekday,
    required this.patients,
    required this.billed,
    required this.collected,
    required this.expenses,
    required this.net,
    required this.closed,
  });

  factory DayBookMonthDayModel.fromJson(Map<String, dynamic> json) {
    return DayBookMonthDayModel(
      date: _parseStr(json['date']),
      dateBs: _parseStr(json['date_bs']),
      weekday: _parseStr(json['weekday']),
      patients: _parseInt(json['patients']),
      billed: _parseNum(json['billed']),
      collected: _parseNum(json['collected']),
      expenses: _parseNum(json['expenses']),
      net: _parseNum(json['net']),
      closed: _parseStr(json['closed']),
    );
  }

  final String date;
  final String dateBs;
  final String weekday;
  final int patients;
  final num billed;
  final num collected;
  final num expenses;
  final num net;
  final String closed;
}

class DayBookMonthTotalsModel {
  const DayBookMonthTotalsModel({
    required this.patients,
    required this.billed,
    required this.collected,
    required this.expenses,
    required this.net,
  });

  factory DayBookMonthTotalsModel.fromJson(Map<String, dynamic> json) {
    return DayBookMonthTotalsModel(
      patients: _parseInt(json['patients']),
      billed: _parseNum(json['billed']),
      collected: _parseNum(json['collected']),
      expenses: _parseNum(json['expenses']),
      net: _parseNum(json['net']),
    );
  }

  final int patients;
  final num billed;
  final num collected;
  final num expenses;
  final num net;
}

class DayBookExpenseCategoryTotalModel {
  const DayBookExpenseCategoryTotalModel({
    required this.category,
    required this.amount,
  });

  factory DayBookExpenseCategoryTotalModel.fromJson(Map<String, dynamic> json) {
    return DayBookExpenseCategoryTotalModel(
      category: _parseStr(json['category']),
      amount: _parseNum(json['amount']),
    );
  }

  final String category;
  final num amount;
}

class DayBookVisitCheckModel {
  const DayBookVisitCheckModel({
    required this.patient,
    required this.patientCode,
    required this.patientName,
    required this.recorded,
    required this.packages,
    this.booked,
    this.defaultPackage,
  });

  factory DayBookVisitCheckModel.fromJson(Map<String, dynamic> json) {
    final rawBooked = json['booked'];
    final rawRecorded = json['recorded'];
    final rawPackages = json['packages'];

    return DayBookVisitCheckModel(
      patient: _parseStr(json['patient']),
      patientCode: _parseStr(json['patient_code']),
      patientName: _parseStr(json['patient_name']),
      booked: rawBooked is Map
          ? DayBookVisitBookingModel.fromJson(_asJsonMap(rawBooked))
          : null,
      recorded: rawRecorded is List
          ? List<Object?>.unmodifiable(rawRecorded)
          : const [],
      packages: rawPackages is List
          ? rawPackages
                .whereType<Map>()
                .map((e) => DayBookVisitPackageModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <DayBookVisitPackageModel>[],
      defaultPackage: _parseNullableStr(json['default_package']),
    );
  }

  final String patient;
  final String patientCode;
  final String patientName;
  final DayBookVisitBookingModel? booked;

  /// Raw recorded list — left untyped until a non-empty sample payload is provided.
  final List<Object?> recorded;
  final List<DayBookVisitPackageModel> packages;
  final String? defaultPackage;
}

class DayBookVisitBookingModel {
  const DayBookVisitBookingModel({
    required this.id,
    required this.time,
    required this.status,
    required this.kind,
    required this.physio,
  });

  factory DayBookVisitBookingModel.fromJson(Map<String, dynamic> json) {
    return DayBookVisitBookingModel(
      id: _parseStr(json['id']),
      time: _parseStr(json['time']),
      status: _parseStr(json['status']),
      kind: _parseStr(json['kind']),
      physio: _parseStr(json['physio']),
    );
  }

  final String id;
  final String time;
  final String status;
  final String kind;
  final String physio;
}

class DayBookVisitPackageModel {
  const DayBookVisitPackageModel({
    required this.id,
    required this.name,
    required this.sessions,
    required this.used,
    required this.left,
    required this.expiresOn,
    required this.expiresBs,
  });

  factory DayBookVisitPackageModel.fromJson(Map<String, dynamic> json) {
    return DayBookVisitPackageModel(
      id: _parseStr(json['id']),
      name: _parseStr(json['name']),
      sessions: _parseInt(json['sessions']),
      used: _parseInt(json['used']),
      left: _parseInt(json['left']),
      expiresOn: _parseStr(json['expires_on']),
      expiresBs: _parseStr(json['expires_bs']),
    );
  }

  final String id;
  final String name;
  final int sessions;
  final int used;
  final int left;
  final String expiresOn;
  final String expiresBs;
}

class DayBookRecordVisitResultModel {
  const DayBookRecordVisitResultModel({
    required this.appointment,
    required this.status,
  });

  factory DayBookRecordVisitResultModel.fromJson(Map<String, dynamic> json) {
    return DayBookRecordVisitResultModel(
      appointment: _parseStr(json['appointment']),
      status: _parseStr(json['status']),
    );
  }

  final String appointment;
  final String status;

  String get statusLabel {
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
}

class AccountingSettingsModel {
  const AccountingSettingsModel({
    required this.company,
    required this.incomeLedger,
    required this.goodsLedger,
    required this.vatLedger,
    required this.partyLedger,
    required this.partyPerPatient,
    required this.advanceLedger,
    required this.modeLedgers,
  });

  factory AccountingSettingsModel.fromJson(Map<String, dynamic> json) {
    return AccountingSettingsModel(
      company: _parseStr(json['company']),
      incomeLedger: _parseStr(json['income_ledger']),
      goodsLedger: _parseStr(json['goods_ledger']),
      vatLedger: _parseStr(json['vat_ledger']),
      partyLedger: _parseStr(json['party_ledger']),
      partyPerPatient: _parseBool(json['party_per_patient']),
      advanceLedger: _parseStr(json['advance_ledger']),
      modeLedgers: AccountingModeLedgersModel.fromJson(
        _asJsonMap(json['mode_ledgers']),
      ),
    );
  }

  final String company;
  final String incomeLedger;
  final String goodsLedger;
  final String vatLedger;
  final String partyLedger;
  final bool partyPerPatient;
  final String advanceLedger;
  final AccountingModeLedgersModel modeLedgers;
}

class AccountingModeLedgersModel {
  const AccountingModeLedgersModel({
    required this.cash,
    required this.esewa,
    required this.khalti,
    required this.fonepay,
    required this.bank,
    required this.card,
  });

  factory AccountingModeLedgersModel.fromJson(Map<String, dynamic> json) {
    return AccountingModeLedgersModel(
      cash: _parseStr(json['cash']),
      esewa: _parseStr(json['esewa']),
      khalti: _parseStr(json['khalti']),
      fonepay: _parseStr(json['fonepay']),
      bank: _parseStr(json['bank']),
      card: _parseStr(json['card']),
    );
  }

  final String cash;
  final String esewa;
  final String khalti;
  final String fonepay;
  final String bank;
  final String card;
}

class ExpenseCategoryModel {
  const ExpenseCategoryModel({
    required this.id,
    required this.name,
    required this.active,
    required this.sort,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: _parseStr(json['id']),
      name: _parseStr(json['name']),
      active: _parseBool(json['active']),
      sort: _parseInt(json['sort']),
    );
  }

  final String id;
  final String name;
  final bool active;
  final int sort;
}

class ExpensesResponseModel {
  const ExpensesResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory ExpensesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    return ExpensesResponseModel(
      count: _parseInt(json['count']),
      next: _parseNullableStr(json['next']),
      previous: _parseNullableStr(json['previous']),
      results: rawResults is List
          ? rawResults
                .whereType<Map>()
                .map((e) => ExpenseModel.fromJson(_asJsonMap(e)))
                .toList(growable: false)
          : const <ExpenseModel>[],
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<ExpenseModel> results;
}

class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.date,
    required this.dateBs,
    required this.branch,
    required this.branchName,
    required this.category,
    required this.categoryName,
    required this.amount,
    required this.mode,
    required this.modeLabel,
    required this.paidTo,
    required this.reference,
    required this.note,
    required this.createdByName,
    required this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: _parseStr(json['id']),
      date: _parseStr(json['date']),
      dateBs: _parseStr(json['date_bs']),
      branch: _parseStr(json['branch']),
      branchName: _parseStr(json['branch_name']),
      category: _parseStr(json['category']),
      categoryName: _parseStr(json['category_name']),
      amount: _parseNum(json['amount']),
      mode: _parseStr(json['mode']),
      modeLabel: _parseStr(json['mode_label']),
      paidTo: _parseStr(json['paid_to']),
      reference: _parseStr(json['reference']),
      note: _parseStr(json['note']),
      createdByName: _parseStr(json['created_by_name']),
      createdAt: _parseStr(json['created_at']),
    );
  }

  final String id;
  final String date;
  final String dateBs;
  final String branch;
  final String branchName;
  final String category;
  final String categoryName;
  final num amount;
  final String mode;
  final String modeLabel;
  final String paidTo;
  final String reference;
  final String note;
  final String createdByName;
  final String createdAt;
}
