import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

/// Single key/value row shown inside an expanded Audit Log event card.
@immutable
class AuditLogDetailField {
  const AuditLogDetailField({required this.label, required this.value});

  final String label;
  final String value;
}

/// Pure presentation view model representing a single event on `AuditLogPage`.
@immutable
class AuditLogEventItem {
  const AuditLogEventItem({
    required this.id,
    required this.actionLabel,
    required this.recordLabel,
    this.actionTone = StatusTone.neutral,
    this.areaLabel = '',
    this.dateText = '',
    this.timeText = '',
    this.actorName = '',
    this.details = const <AuditLogDetailField>[],
  });

  final String id;
  final String actionLabel;
  final StatusTone actionTone;
  final String areaLabel;
  final String recordLabel;
  final String dateText;
  final String timeText;
  final String actorName;
  final List<AuditLogDetailField> details;
}
