import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/daybook_api_service.dart';
import '../data/daybook_model.dart';
import '../pages/daybook_page.dart';
import 'daybook_action_sheets.dart';

const List<AppDropdownOption<String>> _kBsMonthOptions =
    <AppDropdownOption<String>>[
      AppDropdownOption<String>(value: '1', label: 'Baisakh'),
      AppDropdownOption<String>(value: '2', label: 'Jestha'),
      AppDropdownOption<String>(value: '3', label: 'Ashadh'),
      AppDropdownOption<String>(value: '4', label: 'Shrawan'),
      AppDropdownOption<String>(value: '5', label: 'Bhadra'),
      AppDropdownOption<String>(value: '6', label: 'Ashwin'),
      AppDropdownOption<String>(value: '7', label: 'Kartik'),
      AppDropdownOption<String>(value: '8', label: 'Mangsir'),
      AppDropdownOption<String>(value: '9', label: 'Poush'),
      AppDropdownOption<String>(value: '10', label: 'Magh'),
      AppDropdownOption<String>(value: '11', label: 'Falgun'),
      AppDropdownOption<String>(value: '12', label: 'Chaitra'),
    ];

const List<AppDropdownOption<String>> _kPaymentModeOptions =
    <AppDropdownOption<String>>[
      AppDropdownOption<String>(value: '', label: 'All modes'),
      AppDropdownOption<String>(value: 'cash', label: 'Cash'),
      AppDropdownOption<String>(value: 'esewa', label: 'eSewa'),
      AppDropdownOption<String>(value: 'khalti', label: 'Khalti'),
      AppDropdownOption<String>(value: 'fonepay', label: 'Fonepay'),
      AppDropdownOption<String>(value: 'bank', label: 'Bank'),
      AppDropdownOption<String>(value: 'card', label: 'Card'),
    ];

class DayBookHost extends StatefulWidget {
  const DayBookHost({this.apiService, this.branchId, super.key});

  final DayBookApiService? apiService;
  final String? branchId;

  @override
  State<DayBookHost> createState() => _DayBookHostState();
}

class _DayBookHostState extends State<DayBookHost> {
  late final DayBookApiService _apiService;

  DayBookResponseModel? _dayBook;
  DayBookMonthResponseModel? _monthData;
  List<ExpenseCategoryModel> _expenseCategories =
      const <ExpenseCategoryModel>[];
  ExpensesResponseModel? _expensesResponse;

  String? _selectedDate;
  String _selectedPhysioId = '';
  String _selectedModeId = '';
  String? _expenseFromDate;
  String? _expenseToDate;
  String _selectedExpenseCategoryId = '';
  int? _selectedMonth;
  int? _selectedYear;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? DayBookApiService();
    _loadAll();
  }

  Future<void> _loadAll({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final results = await Future.wait<Object>([
        _apiService.fetchDayBook(
          date: _selectedDate,
          branch: widget.branchId,
          physio: _selectedPhysioId,
          mode: _selectedModeId,
        ),
        _apiService.fetchMonth(
          branch: widget.branchId,
          month: _selectedMonth,
          year: _selectedYear,
        ),
        _apiService.fetchExpenseCategories(),
        _apiService.fetchExpenses(
          from: _expenseFromDate,
          to: _expenseToDate,
          category: _selectedExpenseCategoryId,
          branchId: widget.branchId,
        ),
      ]);

      if (!mounted) return;
      final dayBook = results[0] as DayBookResponseModel;
      final monthData = results[1] as DayBookMonthResponseModel;
      final categories = results[2] as List<ExpenseCategoryModel>;
      final expenses = results[3] as ExpensesResponseModel;

      setState(() {
        _dayBook = dayBook;
        _monthData = monthData;
        _expenseCategories = categories;
        _expensesResponse = expenses;
        _selectedDate = dayBook.date.isNotEmpty ? dayBook.date : _selectedDate;
        _selectedMonth = monthData.month > 0 ? monthData.month : _selectedMonth;
        _selectedYear = monthData.year > 0 ? monthData.year : _selectedYear;
        _isLoading = false;
        _errorMessage = null;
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
        _errorMessage = 'Unable to load Day Book. Please try again.';
      });
    }
  }

  Future<void> _loadDayBookOnly() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final dayBook = await _apiService.fetchDayBook(
        date: _selectedDate,
        branch: widget.branchId,
        physio: _selectedPhysioId,
        mode: _selectedModeId,
      );

      if (!mounted) return;
      setState(() {
        _dayBook = dayBook;
        _selectedDate = dayBook.date.isNotEmpty ? dayBook.date : _selectedDate;
        _isLoading = false;
        _errorMessage = null;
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
        _errorMessage = 'Unable to load Day Book. Please try again.';
      });
    }
  }

  Future<void> _loadMonthOnly() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final monthData = await _apiService.fetchMonth(
        branch: widget.branchId,
        month: _selectedMonth,
        year: _selectedYear,
      );

      if (!mounted) return;
      setState(() {
        _monthData = monthData;
        _selectedMonth = monthData.month > 0 ? monthData.month : _selectedMonth;
        _selectedYear = monthData.year > 0 ? monthData.year : _selectedYear;
        _isLoading = false;
        _errorMessage = null;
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
        _errorMessage = 'Unable to load monthly Day Book. Please try again.';
      });
    }
  }

  Future<void> _loadExpensesOnly() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final expenses = await _apiService.fetchExpenses(
        from: _expenseFromDate,
        to: _expenseToDate,
        category: _selectedExpenseCategoryId,
        branchId: widget.branchId,
      );

      if (!mounted) return;
      setState(() {
        _expensesResponse = expenses;
        _isLoading = false;
        _errorMessage = null;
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
        _errorMessage = 'Unable to load expenses. Please try again.';
      });
    }
  }

  Future<void> _pickExpenseDate({required bool isFrom}) async {
    final initial =
        _parseIsoDate(isFrom ? _expenseFromDate : _expenseToDate) ??
        _parseIsoDate(_dayBook?.today) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    final formatted = _formatIsoDate(picked);
    if (isFrom) {
      _expenseFromDate = formatted;
    } else {
      _expenseToDate = formatted;
    }
    await _loadExpensesOnly();
  }

  void _onExpenseCategoryChanged(String? value) {
    final next = value ?? '';
    if (next == _selectedExpenseCategoryId) return;
    _selectedExpenseCategoryId = next;
    _loadExpensesOnly();
  }

  Future<void> _openCategoriesSheet() async {
    var didChange = false;
    await DayBookExpenseCategoriesSheet.show(
      context,
      categories: _expenseCategories,
      apiService: _apiService,
      onChanged: (updated) {
        didChange = true;
        if (!mounted) return;
        setState(() => _expenseCategories = updated);
      },
    );
    if (didChange && mounted) {
      await _loadAll(showLoader: false);
    }
  }

  Future<void> _handleAddExpense() async {
    final dayBook = _dayBook;
    final firstBranchId =
        widget.branchId ??
        (dayBook != null && dayBook.closings.isNotEmpty
            ? dayBook.closings.first.branch
            : (dayBook != null && dayBook.options.branches.isNotEmpty
                  ? dayBook.options.branches.first.id
                  : null));
    final initialDate = _selectedDate ?? dayBook?.date ?? dayBook?.today ?? '';

    final created = await DayBookAddExpenseSheet.show(
      context,
      apiService: _apiService,
      categories: _expenseCategories,
      initialDate: initialDate,
      branchId: firstBranchId,
    );
    if (created != null && mounted) {
      AppSnackbar.success(context, message: 'Expense saved.');
      await _loadAll(showLoader: false);
    }
  }

  Future<void> _handleEditExpense(DayBookExpenseItem item) async {
    final expenseId = item.id?.trim() ?? '';
    if (expenseId.isEmpty) return;

    final rawExpenses = _expensesResponse?.results ?? const <ExpenseModel>[];
    final existing = rawExpenses.where((e) => e.id == expenseId).firstOrNull;
    if (existing == null) return;

    final updated = await DayBookAddExpenseSheet.show(
      context,
      apiService: _apiService,
      categories: _expenseCategories,
      initialDate: existing.date,
      branchId: existing.branch.isNotEmpty ? existing.branch : widget.branchId,
      initialExpense: existing,
    );
    if (updated != null && mounted) {
      AppSnackbar.success(context, message: 'Expense updated.');
      await _loadAll(showLoader: false);
    }
  }

  Future<void> _handleRemoveExpense(DayBookExpenseItem item) async {
    final expenseId = item.id?.trim() ?? '';
    if (expenseId.isEmpty) return;

    final label = item.category?.isNotEmpty == true
        ? item.category!
        : item.title;
    final reason = await AppReasonDialog.show(
      context,
      title: 'Remove expense',
      message:
          'Provide a reason for removing "$label" (Rs. ${item.amount.toStringAsFixed(2)}).',
      reasonLabel: 'Reason',
      reasonHint: 'Why is this expense being removed?',
      confirmLabel: 'Remove',
      cancelLabel: 'Cancel',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Enter at least 2 characters.',
      minLength: 2,
      maxLength: 255,
      isDestructive: true,
    );
    if (reason == null || !mounted) return;

    try {
      await _apiService.removeExpense(id: expenseId, reason: reason);
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Expense removed.');
      await _loadAll(showLoader: false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to remove expense.');
    }
  }

  DateTime? _parseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.trim().split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void _shiftDay(int deltaDays) {
    final base = _parseIsoDate(_selectedDate ?? _dayBook?.date) ??
        _parseIsoDate(_dayBook?.today);
    if (base == null) return;
    final next = base.add(Duration(days: deltaDays));
    _selectedDate = _formatIsoDate(next);
    _loadDayBookOnly();
  }

  Future<void> _pickDate() async {
    final initial =
        _parseIsoDate(_selectedDate ?? _dayBook?.date) ??
        _parseIsoDate(_dayBook?.today) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    _selectedDate = _formatIsoDate(picked);
    await _loadDayBookOnly();
  }

  void _onPhysioChanged(String? value) {
    final next = value ?? '';
    if (next == _selectedPhysioId) return;
    _selectedPhysioId = next;
    _loadDayBookOnly();
  }

  void _onModeChanged(String? value) {
    final next = value ?? '';
    if (next == _selectedModeId) return;
    _selectedModeId = next;
    _loadDayBookOnly();
  }

  void _onMonthChanged(String? value) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed == _selectedMonth) return;
    _selectedMonth = parsed;
    _loadMonthOnly();
  }

  void _onYearChanged(String? value) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed == _selectedYear) return;
    _selectedYear = parsed;
    _loadMonthOnly();
  }

  Future<void> _handleAddSession() async {
    final dayBook = _dayBook;
    if (dayBook == null) return;
    final firstBranchId =
        widget.branchId ??
        (dayBook.closings.isNotEmpty
            ? dayBook.closings.first.branch
            : (dayBook.options.branches.isNotEmpty
                  ? dayBook.options.branches.first.id
                  : null));

    final result = await DayBookRecordVisitSheet.show(
      context,
      apiService: _apiService,
      physios: dayBook.options.physios,
      branchId: firstBranchId,
    );
    if (result != null && mounted) {
      final status = result.statusLabel;
      AppSnackbar.success(
        context,
        message: status.isNotEmpty
            ? 'Visit recorded ($status).'
            : 'Visit recorded.',
      );
      await _loadAll(showLoader: false);
    }
  }

  Future<void> _handleAccountantExport() async {
    final dayBook = _dayBook;
    if (dayBook == null) return;
    final firstBranchId =
        widget.branchId ??
        (dayBook.closings.isNotEmpty
            ? dayBook.closings.first.branch
            : (dayBook.options.branches.isNotEmpty
                  ? dayBook.options.branches.first.id
                  : null));
    final from = (_monthData?.from.isNotEmpty == true)
        ? _monthData!.from
        : dayBook.date;
    final to = (_monthData?.to.isNotEmpty == true)
        ? _monthData!.to
        : dayBook.date;

    await DayBookAccountantExportSheet.show(
      context,
      apiService: _apiService,
      initialFrom: from,
      initialTo: to,
      branchId: firstBranchId,
    );
  }

  Future<void> _handleCloseOrReopenDay() async {
    final dayBook = _dayBook;
    if (dayBook == null || dayBook.closings.isEmpty) return;

    final summary = dayBook.closings.first;
    final isOpen =
        summary.closing == null ||
        summary.closing!.status.toLowerCase() != 'closed';

    if (isOpen) {
      final result = await DayBookCloseDaySheet.show(
        context,
        apiService: _apiService,
        closingSummary: summary,
        date: dayBook.date,
        dateBs: dayBook.dateBs,
      );
      if (result != null && mounted) {
        AppSnackbar.success(
          context,
          message: 'Day closed (${result.branchName}).',
        );
        await _loadAll(showLoader: false);
      }
      return;
    }

    final reason = await AppReasonDialog.show(
      context,
      title: 'Reopen day',
      message: 'Provide a reason for reopening ${dayBook.dateBs.isNotEmpty ? dayBook.dateBs : dayBook.date}.',
      reasonLabel: 'Reason',
      reasonHint: 'Why is this day being reopened?',
      confirmLabel: 'Reopen day',
      cancelLabel: 'Cancel',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Reason must be at least 5 characters.',
    );
    if (reason == null || !mounted) return;

    try {
      await _apiService.reopenDay(
        branchId: summary.branch,
        date: dayBook.date,
        reason: reason,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Day reopened.');
      await _loadAll(showLoader: false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to reopen day.');
    }
  }

  Future<void> _handleUndoVisit(DayBookEntryItem item) async {
    final appointmentId = item.appointmentId?.trim() ?? '';
    if (appointmentId.isEmpty || !item.canUndo) return;

    final reason = await AppReasonDialog.show(
      context,
      title: 'Undo visit',
      message:
          'Provide a reason for undoing ${item.patientName}\'s visit today.',
      reasonLabel: 'Reason',
      reasonHint: 'Why is this visit being undone?',
      confirmLabel: 'Undo visit',
      cancelLabel: 'Cancel',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Enter at least 2 characters.',
      minLength: 2,
      maxLength: 255,
      isDestructive: true,
    );
    if (reason == null || !mounted) return;

    try {
      await _apiService.undoVisit(
        appointmentId: appointmentId,
        reason: reason,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Visit undone.');
      await _loadAll(showLoader: false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to undo visit.');
    }
  }

  List<DayBookEntryItem> _buildRegisterEntries(DayBookResponseModel? dayBook) {
    if (dayBook == null) return const <DayBookEntryItem>[];
    final showPrice = dayBook.priceShown == 'price';
    return dayBook.rows
        .map((row) {
          final detailParts = <String>[
            if (row.service.isNotEmpty) row.service,
            if (row.physio.isNotEmpty) row.physio,
            if (row.phone.isNotEmpty) row.phone,
            if (row.invoiceNumber.isNotEmpty) 'Inv ${row.invoiceNumber}',
            if (row.modes.isNotEmpty) row.modes.join(', '),
            if (row.discount > 0) 'Disc Rs. ${row.discount.toStringAsFixed(2)}',
            if (row.paid > 0) 'Paid Rs. ${row.paid.toStringAsFixed(2)}',
            if (row.due > 0) 'Due Rs. ${row.due.toStringAsFixed(2)}',
          ];

          return DayBookEntryItem(
            serialNumber: row.sn,
            patientCode: row.patientCode,
            patientName: row.patientName,
            totalSessionsText: row.sessions.total?.toString(),
            attendedText: '${row.sessions.done}',
            priceAmount: showPrice ? row.price : row.net,
            extraDetailsText: detailParts.join(' · '),
            appointmentId: row.appointment,
            canUndo: row.canUndo,
          );
        })
        .toList(growable: false);
  }

  List<AppDropdownOption<String>> _buildPhysioOptions(
    DayBookResponseModel? dayBook,
  ) {
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'All physios'),
      if (dayBook != null)
        ...dayBook.options.physios.map(
          (p) => AppDropdownOption<String>(value: p.id, label: p.name),
        ),
    ];
  }

  List<AppDropdownOption<String>> _buildYearOptions(
    DayBookMonthResponseModel? monthData,
  ) {
    final centerYear = _selectedYear ?? monthData?.year;
    if (centerYear == null || centerYear <= 0) {
      return const <AppDropdownOption<String>>[];
    }
    return List<AppDropdownOption<String>>.generate(4, (index) {
      final y = centerYear - 2 + index;
      return AppDropdownOption<String>(value: '$y', label: '$y');
    });
  }

  List<DayBookModeTotalItem> _buildCollectedByMode(
    DayBookResponseModel? dayBook,
  ) {
    if (dayBook == null) return const <DayBookModeTotalItem>[];
    final c = dayBook.collected;
    return <DayBookModeTotalItem>[
      DayBookModeTotalItem(label: 'Cash', amount: c.cash),
      DayBookModeTotalItem(label: 'eSewa', amount: c.esewa),
      DayBookModeTotalItem(label: 'Khalti', amount: c.khalti),
      DayBookModeTotalItem(label: 'Fonepay', amount: c.fonepay),
      DayBookModeTotalItem(label: 'Bank', amount: c.bank),
      DayBookModeTotalItem(label: 'Card', amount: c.card),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dayBook = _dayBook;
    final monthData = _monthData;

    final physioOptions = _buildPhysioOptions(dayBook);
    final selectedPhysio = physioOptions.any((o) => o.value == _selectedPhysioId)
        ? _selectedPhysioId
        : '';

    final firstClosing =
        dayBook != null && dayBook.closings.isNotEmpty
            ? dayBook.closings.first
            : null;

    final yearOptions = _buildYearOptions(monthData);
    final selectedYearStr = _selectedYear != null ? '$_selectedYear' : null;
    final validYearStr =
        selectedYearStr != null &&
            yearOptions.any((o) => o.value == selectedYearStr)
        ? selectedYearStr
        : null;

    final selectedMonthStr = _selectedMonth != null ? '$_selectedMonth' : null;
    final validMonthStr =
        selectedMonthStr != null &&
            _kBsMonthOptions.any((o) => o.value == selectedMonthStr)
        ? selectedMonthStr
        : null;

    final dateText = dayBook == null
        ? null
        : (dayBook.dateBs.isNotEmpty ? dayBook.dateBs : dayBook.date);
    final calendarSystem = dayBook == null
        ? null
        : (dayBook.dateBs.isNotEmpty ? 'BS' : 'AD');

    final summaryMeta = dayBook == null
        ? null
        : '${dayBook.totals.newCount} new · ${dayBook.totals.oldCount} old';

    final monthHeading = monthData == null
        ? null
        : '${monthData.monthName} ${monthData.year} (${monthData.from} to ${monthData.to})';

    final monthDays = monthData == null
        ? const <DayBookMonthDayItem>[]
        : monthData.days
              .map(
                (d) => DayBookMonthDayItem(
                  dayLabel: d.dateBs.isNotEmpty
                      ? '${d.dateBs} · ${d.weekday}'
                      : '${d.date} · ${d.weekday}',
                  patientsText: '${d.patients}',
                  billedAmount: d.billed,
                  collectedAmount: d.collected,
                  expensesAmount: d.expenses,
                  netAmount: d.net,
                  isClosed: d.closed.isNotEmpty,
                ),
              )
              .toList(growable: false);

    final monthExpensesByCategory = monthData == null
        ? const <DayBookModeTotalItem>[]
        : monthData.expensesByCategory
              .map(
                (e) =>
                    DayBookModeTotalItem(label: e.category, amount: e.amount),
              )
              .toList(growable: false);

    final expenseCategoryOptions = <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'All categories'),
      ..._expenseCategories.map(
        (c) => AppDropdownOption<String>(value: c.id, label: c.name),
      ),
    ];
    final validExpenseCategoryId =
        expenseCategoryOptions.any((o) => o.value == _selectedExpenseCategoryId)
        ? _selectedExpenseCategoryId
        : '';

    final rawExpenses = _expensesResponse?.results ?? const <ExpenseModel>[];
    final expenseItems = rawExpenses
        .map(
          (e) => DayBookExpenseItem(
            id: e.id,
            title: e.categoryName.isNotEmpty
                ? e.categoryName
                : (e.note.isNotEmpty ? e.note : 'Expense'),
            amount: e.amount,
            dateText: e.dateBs.isNotEmpty ? e.dateBs : e.date,
            category: e.categoryName,
            note: e.note,
            paidTo: e.paidTo,
            referenceNo: e.reference,
            modeLabel: e.modeLabel.isNotEmpty ? e.modeLabel : e.mode,
          ),
        )
        .toList(growable: false);

    final registerExpenses = dayBook == null
        ? const <DayBookExpenseItem>[]
        : rawExpenses
              .where((e) => e.date == dayBook.date)
              .map(
                (e) => DayBookExpenseItem(
                  id: e.id,
                  title: e.categoryName.isNotEmpty
                      ? e.categoryName
                      : (e.note.isNotEmpty ? e.note : 'Expense'),
                  amount: e.amount,
                  dateText: e.dateBs.isNotEmpty ? e.dateBs : e.date,
                  category: e.categoryName,
                  note: e.note,
                  paidTo: e.paidTo,
                  referenceNo: e.reference,
                  modeLabel: e.modeLabel.isNotEmpty ? e.modeLabel : e.mode,
                ),
              )
              .toList(growable: false);

    final expensesTotal = rawExpenses.fold<num>(
      0,
      (sum, item) => sum + item.amount,
    );
    final expensesFooterSummary = _expensesResponse == null
        ? null
        : '${_expensesResponse!.count} expense${_expensesResponse!.count == 1 ? '' : 's'}';

    final registerEntries = _buildRegisterEntries(dayBook);
    final registerFooterSummary = dayBook == null
        ? null
        : '${dayBook.totals.patients} patient${dayBook.totals.patients == 1 ? '' : 's'} · ${dayBook.totals.newCount} new · ${dayBook.totals.oldCount} old';
    final registerFooterTotal = dayBook == null
        ? null
        : (dayBook.priceShown == 'price'
              ? dayBook.totals.price
              : dayBook.totals.net);

    return DayBookPage(
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      selectedDateText: dateText,
      calendarSystemText: calendarSystem,
      summaryDateText: dateText,
      summaryWeekdayText: dayBook?.weekday,
      summaryMetaText: summaryMeta,
      isDayOpen: firstClosing == null
          ? null
          : (firstClosing.closing == null ||
                firstClosing.closing!.status.toLowerCase() != 'closed'),
      expectedDrawerCash: firstClosing?.expectedCash,
      physioOptions: physioOptions,
      selectedPhysioId: selectedPhysio,
      modeOptions: _kPaymentModeOptions,
      selectedModeId: _selectedModeId,
      entries: registerEntries,
      registerFooterSummary: registerFooterSummary,
      registerFooterTotal: registerFooterTotal,
      collectedByMode: _buildCollectedByMode(dayBook),
      totalCollectedAmount: dayBook?.collectedTotal,
      duesCollectedAmount: dayBook?.duesCollected,
      duesCreatedAmount: dayBook?.totals.due,
      registerPatientsText: dayBook == null ? null : '${dayBook.totals.patients}',
      registerExpensesAmount: dayBook?.expensesTotal,
      registerExpenses: registerExpenses,
      expenses: expenseItems,
      expenseFromDateText: _expenseFromDate,
      expenseToDateText: _expenseToDate,
      expenseCalendarSystemText:
          (_expenseFromDate != null || _expenseToDate != null) ? 'AD' : null,
      expenseCategoryOptions: expenseCategoryOptions,
      selectedExpenseCategoryId: validExpenseCategoryId,
      expensesFooterSummary: expensesFooterSummary,
      expensesFooterTotal: _expensesResponse == null ? null : expensesTotal,
      monthOptions: _kBsMonthOptions,
      selectedMonthId: validMonthStr,
      yearOptions: yearOptions,
      selectedYearId: validYearStr,
      monthHeadingText: monthHeading,
      monthVisitsText: monthData == null ? null : '${monthData.totals.patients}',
      monthBilledAmount: monthData?.totals.billed,
      monthCollectedAmount: monthData?.totals.collected,
      monthExpensesAmount: monthData?.totals.expenses,
      monthNetAmount: monthData?.totals.net,
      monthDays: monthDays,
      monthExpensesByCategory: monthExpensesByCategory,
      onPreviousDay: () => _shiftDay(-1),
      onNextDay: () => _shiftDay(1),
      onDateTap: _pickDate,
      onPhysioChanged: _onPhysioChanged,
      onModeChanged: _onModeChanged,
      onAddSessionTap: dayBook == null ? null : _handleAddSession,
      onAccountantExportTap: dayBook == null ? null : _handleAccountantExport,
      onCloseDayTap:
          dayBook == null || dayBook.closings.isEmpty
              ? null
              : _handleCloseOrReopenDay,
      onExpenseFromDateTap: () => _pickExpenseDate(isFrom: true),
      onExpenseToDateTap: () => _pickExpenseDate(isFrom: false),
      onExpenseCategoryChanged: _onExpenseCategoryChanged,
      onCategoriesTap: _openCategoriesSheet,
      onAddExpenseTap: _handleAddExpense,
      onEditExpenseTap: _handleEditExpense,
      onRemoveExpenseTap: _handleRemoveExpense,
      onUndoEntryTap: _handleUndoVisit,
      onMonthChanged: _onMonthChanged,
      onYearChanged: _onYearChanged,
      onRetry: () => _loadAll(),
      onRefresh: () => _loadAll(showLoader: false),
    );
  }
}
