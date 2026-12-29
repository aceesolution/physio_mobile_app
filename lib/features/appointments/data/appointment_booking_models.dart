import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../classes/data/class_session_model.dart';

class AppointmentCalendarDayModel {
  const AppointmentCalendarDayModel({
    required this.date,
    required this.bs,
    required this.open,
    required this.close,
  });

  factory AppointmentCalendarDayModel.fromJson(Map<String, dynamic> json) {
    return AppointmentCalendarDayModel(
      date: (json['date'] as String?)?.trim() ?? '',
      bs: (json['bs'] as String?)?.trim() ?? '',
      open: (json['open'] as String?)?.trim() ?? '',
      close: (json['close'] as String?)?.trim() ?? '',
    );
  }

  final String date;
  final String bs;
  final String open;
  final String close;

  String get hoursLabel {
    if (open.isNotEmpty && close.isNotEmpty) return '$open – $close';
    return open.isNotEmpty ? open : close;
  }
}

class AppointmentCourseModel {
  const AppointmentCourseModel({required this.n, required this.of});

  factory AppointmentCourseModel.fromJson(Map<String, dynamic> json) {
    return AppointmentCourseModel(
      n: json['n'] is num ? (json['n'] as num).toInt() : 0,
      of: json['of'] is num ? (json['of'] as num).toInt() : 0,
    );
  }

  final int n;
  final int of;

  String get label => of > 0 ? '$n / $of' : '$n';
}

class AppointmentPackageModel {
  const AppointmentPackageModel({
    required this.label,
    required this.name,
    required this.used,
  });

  factory AppointmentPackageModel.fromJson(Map<String, dynamic> json) {
    return AppointmentPackageModel(
      label: (json['label'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      used: json['used'] == true,
    );
  }

  final String label;
  final String name;
  final bool used;
}

class AppointmentBillModel {
  const AppointmentBillModel({
    required this.id,
    required this.number,
    required this.state,
  });

  factory AppointmentBillModel.fromJson(Map<String, dynamic> json) {
    return AppointmentBillModel(
      id: (json['id'] as String?)?.trim() ?? '',
      number: (json['number'] as String?)?.trim() ?? '',
      state: (json['state'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String number;
  final String state;

  String get displayLabel {
    if (number.isNotEmpty && state.isNotEmpty) {
      return '$number · ${state[0].toUpperCase()}${state.substring(1)}';
    }
    return number.isNotEmpty ? number : state;
  }
}

class AppointmentsResponseModel {
  const AppointmentsResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory AppointmentsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => AppointmentModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <AppointmentModel>[];

    return AppointmentsResponseModel(
      count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      next: json['next'] is String ? (json['next'] as String).trim() : null,
      previous: json['previous'] is String
          ? (json['previous'] as String).trim()
          : null,
      results: results,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<AppointmentModel> results;
}

class AppointmentModel {
  const AppointmentModel({
    required this.id,
    required this.patient,
    required this.patientName,
    required this.patientCode,
    required this.patientPhone,
    required this.episodeTitle,
    required this.physioName,
    required this.branch,
    required this.branchName,
    required this.kind,
    required this.kindLabel,
    required this.status,
    required this.source,
    required this.start,
    required this.end,
    required this.date,
    required this.dateBs,
    required this.time,
    required this.endTime,
    required this.notes,
    required this.cancelReason,
    required this.createdAt,
    required this.videoUrl,
    this.episode,
    this.physio,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.bill,
    this.package,
    this.series,
    this.course,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    final rawBill = json['bill'];
    final rawPackage = json['package'];
    final rawCourse = json['course'];

    return AppointmentModel(
      id: (json['id'] as String?)?.trim() ?? '',
      patient: (json['patient'] as String?)?.trim() ?? '',
      patientName: (json['patient_name'] as String?)?.trim() ?? '',
      patientCode: (json['patient_code'] as String?)?.trim() ?? '',
      patientPhone: (json['patient_phone'] as String?)?.trim() ?? '',
      episode: json['episode'] is String
          ? (json['episode'] as String).trim()
          : null,
      episodeTitle: (json['episode_title'] as String?)?.trim() ?? '',
      physio: json['physio'] is String
          ? (json['physio'] as String).trim()
          : null,
      physioName: (json['physio_name'] as String?)?.trim() ?? '',
      branch: (json['branch'] as String?)?.trim() ?? '',
      branchName: (json['branch_name'] as String?)?.trim() ?? '',
      kind: (json['kind'] as String?)?.trim() ?? '',
      kindLabel: (json['kind_label'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? '',
      source: (json['source'] as String?)?.trim() ?? '',
      start: (json['start'] as String?)?.trim() ?? '',
      end: (json['end'] as String?)?.trim() ?? '',
      date: (json['date'] as String?)?.trim() ?? '',
      dateBs: (json['date_bs'] as String?)?.trim() ?? '',
      time: (json['time'] as String?)?.trim() ?? '',
      endTime: (json['end_time'] as String?)?.trim() ?? '',
      notes: (json['notes'] as String?)?.trim() ?? '',
      cancelReason: (json['cancel_reason'] as String?)?.trim() ?? '',
      arrivedAt: json['arrived_at'] is String
          ? (json['arrived_at'] as String).trim()
          : null,
      startedAt: json['started_at'] is String
          ? (json['started_at'] as String).trim()
          : null,
      completedAt: json['completed_at'] is String
          ? (json['completed_at'] as String).trim()
          : null,
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
      bill: rawBill is Map
          ? AppointmentBillModel.fromJson(
              rawBill is Map<String, dynamic>
                  ? rawBill
                  : Map<String, dynamic>.from(rawBill),
            )
          : null,
      package: rawPackage is Map
          ? AppointmentPackageModel.fromJson(
              rawPackage is Map<String, dynamic>
                  ? rawPackage
                  : Map<String, dynamic>.from(rawPackage),
            )
          : null,
      series: json['series'] is String
          ? (json['series'] as String).trim()
          : null,
      course: rawCourse is Map
          ? AppointmentCourseModel.fromJson(
              rawCourse is Map<String, dynamic>
                  ? rawCourse
                  : Map<String, dynamic>.from(rawCourse),
            )
          : null,
      videoUrl: (json['video_url'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String patient;
  final String patientName;
  final String patientCode;
  final String patientPhone;
  final String? episode;
  final String episodeTitle;
  final String? physio;
  final String physioName;
  final String branch;
  final String branchName;
  final String kind;
  final String kindLabel;
  final String status;
  final String source;
  final String start;
  final String end;
  final String date;
  final String dateBs;
  final String time;
  final String endTime;
  final String notes;
  final String cancelReason;
  final String? arrivedAt;
  final String? startedAt;
  final String? completedAt;
  final String createdAt;
  final AppointmentBillModel? bill;
  final AppointmentPackageModel? package;
  final String? series;
  final AppointmentCourseModel? course;
  final String videoUrl;

  String get statusLabel => switch (status.trim().toLowerCase()) {
    'booked' => 'Booked',
    'arrived' => 'Checked In',
    'in_session' => 'In Session',
    'completed' => 'Completed',
    'cancelled' => 'Cancelled',
    'no_show' => 'No-show',
    _ => status.isNotEmpty ? status : 'Unknown',
  };

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'arrived' => StatusTone.success,
    'in_session' => StatusTone.info,
    'completed' => StatusTone.success,
    'cancelled' || 'no_show' => StatusTone.danger,
    _ => StatusTone.neutral,
  };

  IconData get statusIcon => switch (status.trim().toLowerCase()) {
    'arrived' => Icons.how_to_reg_outlined,
    'in_session' => Icons.person_outline_rounded,
    'completed' => Icons.check_circle_outline_rounded,
    'cancelled' || 'no_show' => Icons.event_busy_outlined,
    _ => Icons.schedule_rounded,
  };

  String get timeRangeLabel {
    if (time.isNotEmpty && endTime.isNotEmpty) return '$time – $endTime';
    return time.isNotEmpty ? time : endTime;
  }

  String get displayDate {
    if (dateBs.isNotEmpty) return '$dateBs BS';
    return date;
  }
}

class AppointmentCalendarResponseModel {
  const AppointmentCalendarResponseModel({
    required this.branch,
    required this.days,
    required this.appointments,
    required this.classes,
  });

  factory AppointmentCalendarResponseModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final days = rawDays is List
        ? rawDays
              .whereType<Map>()
              .map(
                (item) => AppointmentCalendarDayModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <AppointmentCalendarDayModel>[];

    final rawAppointments = json['appointments'];
    final appointments = rawAppointments is List
        ? rawAppointments
              .whereType<Map>()
              .map(
                (item) => AppointmentModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <AppointmentModel>[];

    final rawClasses = json['classes'];
    final classes = rawClasses is List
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
        : const <ClassSessionModel>[];

    return AppointmentCalendarResponseModel(
      branch: (json['branch'] as String?)?.trim() ?? '',
      days: days,
      appointments: appointments,
      classes: classes,
    );
  }

  final String branch;
  final List<AppointmentCalendarDayModel> days;
  final List<AppointmentModel> appointments;
  final List<ClassSessionModel> classes;

  AppointmentCalendarDayModel? get firstDay =>
      days.isNotEmpty ? days.first : null;
}

class AppointmentSlotsResponseModel {
  const AppointmentSlotsResponseModel({
    required this.date,
    required this.bs,
    required this.open,
    required this.close,
    required this.minutes,
    required this.slots,
  });

  factory AppointmentSlotsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'];
    final parsedSlots = rawSlots is List
        ? rawSlots
              .whereType<String>()
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList()
        : const <String>[];

    return AppointmentSlotsResponseModel(
      date: (json['date'] as String?)?.trim() ?? '',
      bs: (json['bs'] as String?)?.trim() ?? '',
      open: (json['open'] as String?)?.trim() ?? '',
      close: (json['close'] as String?)?.trim() ?? '',
      minutes: json['minutes'] is num ? (json['minutes'] as num).toInt() : 0,
      slots: parsedSlots,
    );
  }

  final String date;
  final String bs;
  final String open;
  final String close;
  final int minutes;
  final List<String> slots;

  String get secondaryLabel {
    final parts = <String>[
      if (bs.isNotEmpty) '$bs BS',
      if (open.isNotEmpty && close.isNotEmpty) '$open–$close',
    ];
    return parts.join(' · ');
  }
}

class AppointmentSeriesResultModel {
  const AppointmentSeriesResultModel({
    required this.appointments,
    required this.skippedCount,
    this.seriesId,
  });

  factory AppointmentSeriesResultModel.fromJson(Map<String, dynamic> json) {
    final rawAppointments = json['appointments'] ?? json['created'];
    final appointments = rawAppointments is List
        ? rawAppointments
              .whereType<Map>()
              .map(
                (item) => AppointmentModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : const <AppointmentModel>[];

    final rawSkipped = json['skipped'];
    final skippedCount = rawSkipped is List
        ? rawSkipped.length
        : (rawSkipped is num ? rawSkipped.toInt() : 0);

    return AppointmentSeriesResultModel(
      appointments: appointments,
      skippedCount: skippedCount,
      seriesId: json['series'] is String
          ? (json['series'] as String).trim()
          : null,
    );
  }

  final List<AppointmentModel> appointments;
  final int skippedCount;
  final String? seriesId;
}
