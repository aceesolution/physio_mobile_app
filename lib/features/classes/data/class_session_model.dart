import '../../../app/theme/app_colors.dart';

class ClassesResponseModel {
  const ClassesResponseModel({required this.classes});

  factory ClassesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawClasses = json['classes'];
    final parsed = rawClasses is List
        ? rawClasses
              .whereType<Map>()
              .map(
                (item) => ClassSessionModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ClassSessionModel>[];

    return ClassesResponseModel(classes: parsed);
  }

  final List<ClassSessionModel> classes;
}

class ClassRosterItemModel {
  const ClassRosterItemModel({
    required this.id,
    required this.patient,
    required this.name,
    required this.code,
    required this.phone,
    required this.status,
    required this.statusLabel,
  });

  factory ClassRosterItemModel.fromJson(Map<String, dynamic> json) {
    return ClassRosterItemModel(
      id: (json['id'] as String?)?.trim() ?? '',
      patient: (json['patient'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      code: (json['code'] as String?)?.trim() ?? '',
      phone: (json['phone'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? '',
      statusLabel: (json['status_label'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String patient;
  final String name;
  final String code;
  final String phone;
  final String status;
  final String statusLabel;

  String get displayStatus {
    if (statusLabel.isNotEmpty) return statusLabel;
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'attended' || 'checked_in' => StatusTone.success,
    'booked' => StatusTone.info,
    'cancelled' || 'no_show' => StatusTone.danger,
    _ => StatusTone.neutral,
  };
}

class ClassSessionModel {
  const ClassSessionModel({
    required this.id,
    required this.title,
    required this.branch,
    required this.branchName,
    required this.physioName,
    required this.start,
    required this.end,
    required this.date,
    required this.dateBs,
    required this.weekday,
    required this.time,
    required this.endTime,
    required this.capacity,
    required this.booked,
    required this.attended,
    required this.notes,
    required this.status,
    required this.cancelReason,
    this.physio,
    this.series,
    this.roster = const <ClassRosterItemModel>[],
  });

  factory ClassSessionModel.fromJson(Map<String, dynamic> json) {
    final rawRoster = json['roster'];
    final parsedRoster = rawRoster is List
        ? rawRoster
              .whereType<Map>()
              .map(
                (item) => ClassRosterItemModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <ClassRosterItemModel>[];

    return ClassSessionModel(
      id: (json['id'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      branch: (json['branch'] as String?)?.trim() ?? '',
      branchName: (json['branch_name'] as String?)?.trim() ?? '',
      physio: (json['physio'] as String?)?.trim(),
      physioName: (json['physio_name'] as String?)?.trim() ?? '',
      start: (json['start'] as String?)?.trim() ?? '',
      end: (json['end'] as String?)?.trim() ?? '',
      date: (json['date'] as String?)?.trim() ?? '',
      dateBs: (json['date_bs'] as String?)?.trim() ?? '',
      weekday: (json['weekday'] as String?)?.trim() ?? '',
      time: (json['time'] as String?)?.trim() ?? '',
      endTime: (json['end_time'] as String?)?.trim() ?? '',
      capacity: json['capacity'] is num ? (json['capacity'] as num).toInt() : 0,
      booked: json['booked'] is num ? (json['booked'] as num).toInt() : 0,
      attended: json['attended'] is num ? (json['attended'] as num).toInt() : 0,
      notes: (json['notes'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? '',
      cancelReason: (json['cancel_reason'] as String?)?.trim() ?? '',
      series: json['series'] is String
          ? (json['series'] as String).trim()
          : null,
      roster: parsedRoster,
    );
  }

  final String id;
  final String title;
  final String branch;
  final String branchName;
  final String? physio;
  final String physioName;
  final String start;
  final String end;
  final String date;
  final String dateBs;
  final String weekday;
  final String time;
  final String endTime;
  final int capacity;
  final int booked;
  final int attended;
  final String notes;
  final String status;
  final String cancelReason;
  final String? series;
  final List<ClassRosterItemModel> roster;

  bool get isFull => capacity > 0 && booked >= capacity;

  String get displayDate {
    if (dateBs.isNotEmpty) {
      return weekday.isNotEmpty ? '$weekday, $dateBs BS' : '$dateBs BS';
    }
    if (date.isNotEmpty) {
      return weekday.isNotEmpty ? '$weekday, $date' : date;
    }
    final parsed = DateTime.tryParse(start);
    if (parsed == null) return '';
    final y = parsed.year.toString().padLeft(4, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final d = parsed.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatClock(String rawIso) {
    final parsed = DateTime.tryParse(rawIso)?.toLocal();
    if (parsed == null) return '';
    final h = parsed.hour.toString().padLeft(2, '0');
    final m = parsed.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get timeRangeLabel {
    final from = time.isNotEmpty ? time : _formatClock(start);
    final to = endTime.isNotEmpty ? endTime : _formatClock(end);
    if (from.isNotEmpty && to.isNotEmpty) return '$from – $to';
    return from.isNotEmpty ? from : to;
  }

  String get occupancyLabel => '$booked / $capacity booked';

  String get statusLabel {
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return '';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'scheduled' || 'active' => StatusTone.success,
    'cancelled' => StatusTone.danger,
    'completed' => StatusTone.info,
    _ => StatusTone.neutral,
  };
}
