import '../../../app/theme/app_colors.dart';

class WaitlistResponseModel {
  const WaitlistResponseModel({required this.entries});

  factory WaitlistResponseModel.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    final parsed = rawEntries is List
        ? rawEntries
              .whereType<Map>()
              .map(
                (item) => WaitlistEntryModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <WaitlistEntryModel>[];

    return WaitlistResponseModel(entries: parsed);
  }

  final List<WaitlistEntryModel> entries;
}

class WaitlistEntryModel {
  const WaitlistEntryModel({
    required this.id,
    required this.patient,
    required this.name,
    required this.code,
    required this.phone,
    required this.email,
    required this.branch,
    required this.branchName,
    required this.physioName,
    required this.kind,
    required this.kindLabel,
    required this.weekdays,
    required this.when,
    required this.whenLabel,
    required this.fromDate,
    required this.fromBs,
    required this.untilBs,
    required this.note,
    required this.status,
    required this.addedBs,
    required this.offered,
    required this.openings,
    this.physio,
    this.untilDate,
  });

  factory WaitlistEntryModel.fromJson(Map<String, dynamic> json) {
    final rawWeekdays = json['weekdays'];
    final parsedWeekdays = rawWeekdays is List
        ? rawWeekdays
              .map((w) => _formatWeekday(w))
              .where((w) => w.isNotEmpty)
              .toList()
        : <String>[];

    final rawOpenings = json['openings'];
    final parsedOpenings = rawOpenings is List
        ? rawOpenings
              .whereType<Map>()
              .map(
                (item) => WaitlistOpeningModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <WaitlistOpeningModel>[];

    return WaitlistEntryModel(
      id: (json['id'] as String?)?.trim() ?? '',
      patient: (json['patient'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      code: (json['code'] as String?)?.trim() ?? '',
      phone: (json['phone'] as String?)?.trim() ?? '',
      email: json['email'] == true,
      branch: (json['branch'] as String?)?.trim() ?? '',
      branchName: (json['branch_name'] as String?)?.trim() ?? '',
      physio: (json['physio'] as String?)?.trim(),
      physioName: (json['physio_name'] as String?)?.trim() ?? '',
      kind: (json['kind'] as String?)?.trim() ?? '',
      kindLabel: (json['kind_label'] as String?)?.trim() ?? '',
      weekdays: parsedWeekdays,
      when: (json['when'] as String?)?.trim() ?? '',
      whenLabel: (json['when_label'] as String?)?.trim() ?? '',
      fromDate: (json['from_date'] as String?)?.trim() ?? '',
      fromBs: (json['from_bs'] as String?)?.trim() ?? '',
      untilDate: (json['until_date'] as String?)?.trim(),
      untilBs: (json['until_bs'] as String?)?.trim() ?? '',
      note: (json['note'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? '',
      addedBs: (json['added_bs'] as String?)?.trim() ?? '',
      offered: (json['offered'] as String?)?.trim() ?? '',
      openings: parsedOpenings,
    );
  }

  final String id;
  final String patient;
  final String name;
  final String code;
  final String phone;
  final bool email;
  final String branch;
  final String branchName;
  final String? physio;
  final String physioName;
  final String kind;
  final String kindLabel;
  final List<String> weekdays;
  final String when;
  final String whenLabel;
  final String fromDate;
  final String fromBs;
  final String? untilDate;
  final String untilBs;
  final String note;
  final String status;
  final String addedBs;
  final String offered;
  final List<WaitlistOpeningModel> openings;

  String get statusLabel {
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return 'Waiting';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'waiting' => StatusTone.info,
    'offered' => StatusTone.warning,
    'booked' => StatusTone.success,
    'cancelled' || 'expired' => StatusTone.danger,
    _ => StatusTone.neutral,
  };

  String get displayKind => kindLabel.isNotEmpty ? kindLabel : kind;
  String get displayWhen => whenLabel.isNotEmpty ? whenLabel : when;

  String get dateRangeLabel {
    final start = fromBs.isNotEmpty ? '$fromBs BS' : fromDate;
    final end = untilBs.isNotEmpty ? '$untilBs BS' : (untilDate ?? '');
    if (start.isNotEmpty && end.isNotEmpty) return '$start – $end';
    return start.isNotEmpty ? 'From $start' : end;
  }

  static String _formatWeekday(Object? raw) {
    if (raw is int) {
      // Backend uses Python weekdays (Monday = 0 .. Sunday = 6).
      return switch (raw) {
        0 => 'Mon',
        1 => 'Tue',
        2 => 'Wed',
        3 => 'Thu',
        4 => 'Fri',
        5 => 'Sat',
        6 => 'Sun',
        _ => '',
      };
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return '';
      return trimmed.length > 3
          ? trimmed[0].toUpperCase() + trimmed.substring(1, 3).toLowerCase()
          : trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
    }
    return '';
  }
}

class WaitlistOpeningModel {
  const WaitlistOpeningModel({
    required this.start,
    required this.dateBs,
    required this.time,
    required this.physio,
    required this.physioName,
  });

  factory WaitlistOpeningModel.fromJson(Map<String, dynamic> json) {
    return WaitlistOpeningModel(
      start: (json['start'] as String?)?.trim() ?? '',
      dateBs: (json['date_bs'] as String?)?.trim() ?? '',
      time: (json['time'] as String?)?.trim() ?? '',
      physio: (json['physio'] as String?)?.trim() ?? '',
      physioName: (json['physio_name'] as String?)?.trim() ?? '',
    );
  }

  final String start;
  final String dateBs;
  final String time;
  final String physio;
  final String physioName;
}
