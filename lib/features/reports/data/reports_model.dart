String _str(dynamic value) => value is String ? value.trim() : '';

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const <String, dynamic>{};
}

class ReportsCatalogModel {
  const ReportsCatalogModel({
    required this.groups,
    required this.branches,
    required this.physios,
    required this.periods,
  });

  factory ReportsCatalogModel.fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'];
    final rawBranches = json['branches'];
    final rawPhysios = json['physios'];
    final rawPeriods = json['periods'];

    return ReportsCatalogModel(
      groups: rawGroups is List
          ? rawGroups
                .whereType<Map>()
                .map((e) => ReportGroupModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <ReportGroupModel>[],
      branches: rawBranches is List
          ? rawBranches
                .whereType<Map>()
                .map((e) => ReportBranchOptionModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <ReportBranchOptionModel>[],
      physios: rawPhysios is List
          ? rawPhysios
                .whereType<Map>()
                .map((e) => ReportPhysioOptionModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <ReportPhysioOptionModel>[],
      periods: rawPeriods is List
          ? rawPeriods
                .whereType<Map>()
                .map((e) => ReportPeriodOptionModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <ReportPeriodOptionModel>[],
    );
  }

  final List<ReportGroupModel> groups;
  final List<ReportBranchOptionModel> branches;
  final List<ReportPhysioOptionModel> physios;
  final List<ReportPeriodOptionModel> periods;
}

class ReportGroupModel {
  const ReportGroupModel({required this.name, required this.reports});

  factory ReportGroupModel.fromJson(Map<String, dynamic> json) {
    final rawReports = json['reports'];
    return ReportGroupModel(
      name: _str(json['name']),
      reports: rawReports is List
          ? rawReports
                .whereType<Map>()
                .map((e) => ReportDefinitionModel.fromJson(_asMap(e)))
                .toList(growable: false)
          : const <ReportDefinitionModel>[],
    );
  }

  final String name;
  final List<ReportDefinitionModel> reports;
}

class ReportDefinitionModel {
  const ReportDefinitionModel({
    required this.key,
    required this.title,
    required this.description,
    required this.filters,
  });

  factory ReportDefinitionModel.fromJson(Map<String, dynamic> json) {
    final rawFilters = json['filters'];
    return ReportDefinitionModel(
      key: _str(json['key']),
      title: _str(json['title']),
      description: _str(json['description']),
      filters: rawFilters is List
          ? rawFilters
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList(growable: false)
          : const <String>[],
    );
  }

  final String key;
  final String title;
  final String description;
  final List<String> filters;
}

class ReportBranchOptionModel {
  const ReportBranchOptionModel({required this.id, required this.name});

  factory ReportBranchOptionModel.fromJson(Map<String, dynamic> json) {
    return ReportBranchOptionModel(
      id: _str(json['id']),
      name: _str(json['name']),
    );
  }

  final String id;
  final String name;
}

class ReportPhysioOptionModel {
  const ReportPhysioOptionModel({required this.id, required this.name});

  factory ReportPhysioOptionModel.fromJson(Map<String, dynamic> json) {
    return ReportPhysioOptionModel(
      id: _str(json['id']),
      name: _str(json['name']),
    );
  }

  final String id;
  final String name;
}

class ReportPeriodOptionModel {
  const ReportPeriodOptionModel({
    required this.key,
    required this.label,
    required this.from,
    required this.to,
    required this.fromBs,
    required this.toBs,
  });

  factory ReportPeriodOptionModel.fromJson(Map<String, dynamic> json) {
    return ReportPeriodOptionModel(
      key: _str(json['key']),
      label: _str(json['label']),
      from: _str(json['from']),
      to: _str(json['to']),
      fromBs: _str(json['from_bs']),
      toBs: _str(json['to_bs']),
    );
  }

  final String key;
  final String label;
  final String from;
  final String to;
  final String fromBs;
  final String toBs;

  String get bsRangeLabel {
    if (fromBs.isNotEmpty && toBs.isNotEmpty) {
      return fromBs == toBs ? '$fromBs BS' : '$fromBs to $toBs BS';
    }
    if (from.isNotEmpty && to.isNotEmpty) {
      return from == to ? from : '$from to $to';
    }
    return '';
  }
}

String _cellText(dynamic value) {
  if (value == null) return '';
  if (value is String) return value.trim();
  return value.toString().trim();
}

class ReportColumnModel {
  const ReportColumnModel({
    required this.key,
    required this.label,
    required this.kind,
  });

  factory ReportColumnModel.fromJson(Map<String, dynamic> json) {
    return ReportColumnModel(
      key: _str(json['key']),
      label: _str(json['label']),
      kind: _str(json['kind']),
    );
  }

  final String key;
  final String label;
  final String kind;

  bool get isNumeric {
    final normalized = kind.trim().toLowerCase();
    return normalized == 'int' ||
        normalized == 'integer' ||
        normalized == 'num' ||
        normalized == 'number' ||
        normalized == 'money' ||
        normalized == 'decimal' ||
        normalized == 'currency' ||
        normalized == 'percent';
  }
}

class ReportDateRangeModel {
  const ReportDateRangeModel({
    required this.from,
    required this.to,
    required this.fromBs,
    required this.toBs,
  });

  factory ReportDateRangeModel.fromJson(Map<String, dynamic> json) {
    return ReportDateRangeModel(
      from: _str(json['from']),
      to: _str(json['to']),
      fromBs: _str(json['from_bs']),
      toBs: _str(json['to_bs']),
    );
  }

  final String from;
  final String to;
  final String fromBs;
  final String toBs;

  String get bsRangeLabel {
    if (fromBs.isNotEmpty && toBs.isNotEmpty) {
      return fromBs == toBs ? '$fromBs BS' : '$fromBs to $toBs BS';
    }
    if (from.isNotEmpty && to.isNotEmpty) {
      return from == to ? from : '$from to $to';
    }
    return '';
  }
}

class ReportTotalEntryModel {
  const ReportTotalEntryModel({
    required this.key,
    required this.label,
    required this.value,
  });

  final String key;
  final String label;
  final String value;
}

class ReportResultModel {
  const ReportResultModel({
    required this.key,
    required this.title,
    required this.group,
    required this.description,
    required this.columns,
    required this.rows,
    required this.totals,
    required this.period,
    required this.branch,
    required this.physio,
  });

  factory ReportResultModel.fromJson(Map<String, dynamic> json) {
    final rawColumns = json['columns'];
    final columns = rawColumns is List
        ? rawColumns
              .whereType<Map>()
              .map((e) => ReportColumnModel.fromJson(_asMap(e)))
              .toList(growable: false)
        : const <ReportColumnModel>[];

    final rawRows = json['rows'];
    final rows = rawRows is List
        ? rawRows
              .whereType<Map>()
              .map((e) {
                final rowMap = _asMap(e);
                return columns
                    .map((col) => _cellText(rowMap[col.key]))
                    .toList(growable: false);
              })
              .toList(growable: false)
        : const <List<String>>[];

    final labelByKey = <String, String>{
      for (final col in columns) col.key: col.label,
    };
    final rawTotals = _asMap(json['totals']);
    final totals = rawTotals.entries
        .map(
          (entry) => ReportTotalEntryModel(
            key: entry.key,
            label: labelByKey[entry.key] ?? entry.key,
            value: _cellText(entry.value),
          ),
        )
        .toList(growable: false);

    return ReportResultModel(
      key: _str(json['key']),
      title: _str(json['title']),
      group: _str(json['group']),
      description: _str(json['description']),
      columns: columns,
      rows: rows,
      totals: totals,
      period: ReportDateRangeModel.fromJson(_asMap(json['period'])),
      branch: _str(json['branch']),
      physio: _str(json['physio']),
    );
  }

  final String key;
  final String title;
  final String group;
  final String description;
  final List<ReportColumnModel> columns;

  /// Ordered display values aligned 1-to-1 with [columns].
  final List<List<String>> rows;
  final List<ReportTotalEntryModel> totals;
  final ReportDateRangeModel period;
  final String branch;
  final String physio;
}

class ReportExportResultModel {
  const ReportExportResultModel({
    required this.isPreparing,
    required this.status,
    this.fileName = '',
    this.contentType = '',
    this.bytes = const <int>[],
  });

  factory ReportExportResultModel.fromPreparingJson(Map<String, dynamic> json) {
    final status = _str(json['status']);
    return ReportExportResultModel(
      isPreparing: status.isEmpty || status.toLowerCase() == 'preparing',
      status: status.isNotEmpty ? status : 'preparing',
    );
  }

  final bool isPreparing;
  final String status;
  final String fileName;
  final String contentType;
  final List<int> bytes;
}
