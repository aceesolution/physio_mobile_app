import 'package:flutter/foundation.dart';

/// Descriptor for a single report entry shown inside a [ReportGroupViewModel].
@immutable
class ReportCatalogItem {
  const ReportCatalogItem({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.groupId = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String groupId;
}

/// Group section of reports shown on `ReportsPage` (e.g., Patients, Finance).
@immutable
class ReportGroupViewModel {
  const ReportGroupViewModel({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<ReportCatalogItem> items;
}

/// Column metadata used by `ReportDetailPage` for card labels and table view.
@immutable
class ReportColumnViewModel {
  const ReportColumnViewModel({
    required this.id,
    required this.label,
    this.isNumeric = false,
  });

  final String id;
  final String label;
  final bool isNumeric;
}

/// Single row of values displayed in `ReportDetailPage`.
@immutable
class ReportRowViewModel {
  const ReportRowViewModel({
    required this.id,
    required this.values,
    this.title = '',
    this.subtitle = '',
  });

  final String id;

  /// Ordered display values aligned with `columns` passed to `ReportDetailPage`.
  final List<String> values;
  final String title;
  final String subtitle;
}

/// Key/value summary item rendered in the Total section of `ReportDetailPage`.
@immutable
class ReportTotalItem {
  const ReportTotalItem({required this.label, required this.value});

  final String label;
  final String value;
}
