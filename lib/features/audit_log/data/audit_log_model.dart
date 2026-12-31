import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

String _str(dynamic value) => value is String ? value.trim() : '';

String? _nullableStr(dynamic value) {
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  return null;
}

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String _formatChangeValue(dynamic raw) {
  if (raw == null) return '—';
  if (raw is List) {
    if (raw.isEmpty) return '—';
    if (raw.length == 2) {
      final before = _formatScalar(raw[0]);
      final after = _formatScalar(raw[1]);
      return '$before → $after';
    }
    return raw.map(_formatScalar).join(', ');
  }
  return _formatScalar(raw);
}

String _formatScalar(dynamic value) {
  if (value == null) return '—';
  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '—' : trimmed;
  }
  return value.toString();
}

String _humanizeField(String key) {
  final cleaned = key.trim().replaceAll('_', ' ');
  if (cleaned.isEmpty) return '';
  return cleaned[0].toUpperCase() + cleaned.substring(1);
}

@immutable
class AuditEventActorModel {
  const AuditEventActorModel({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AuditEventActorModel.fromJson(Map<String, dynamic> json) {
    return AuditEventActorModel(
      id: _str(json['id']),
      name: _str(json['name']),
      email: _str(json['email']),
    );
  }

  final String id;
  final String name;
  final String email;

  String get displayLabel {
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    return id;
  }
}

@immutable
class AuditEventOptionsModel {
  const AuditEventOptionsModel({
    required this.actions,
    required this.modules,
    required this.actors,
  });

  factory AuditEventOptionsModel.fromJson(Map<String, dynamic> json) {
    final rawActions = json['actions'];
    final actions = rawActions is List
        ? rawActions
              .map((item) => item is String ? item.trim() : '')
              .where((item) => item.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final rawModules = json['modules'];
    final modules = rawModules is List
        ? rawModules
              .map((item) => item is String ? item.trim() : '')
              .where((item) => item.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final rawActors = json['actors'];
    final actors = rawActors is List
        ? rawActors
              .whereType<Map>()
              .map(
                (item) => AuditEventActorModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .where((actor) => actor.id.isNotEmpty)
              .toList(growable: false)
        : const <AuditEventActorModel>[];

    return AuditEventOptionsModel(
      actions: actions,
      modules: modules,
      actors: actors,
    );
  }

  final List<String> actions;
  final List<String> modules;
  final List<AuditEventActorModel> actors;
}

@immutable
class AuditEventChangeModel {
  const AuditEventChangeModel({
    required this.field,
    required this.label,
    required this.displayValue,
  });

  final String field;
  final String label;
  final String displayValue;
}

@immutable
class AuditEventModel {
  const AuditEventModel({
    required this.id,
    required this.createdAt,
    required this.dateBs,
    required this.time,
    required this.action,
    required this.module,
    required this.objectType,
    required this.objectId,
    required this.objectLabel,
    required this.changes,
    required this.reason,
    required this.actorName,
    required this.actorEmail,
    required this.userAgent,
    this.actor,
    this.ip,
  });

  factory AuditEventModel.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'];
    final parsedChanges = <AuditEventChangeModel>[];
    if (rawChanges is Map) {
      for (final entry in rawChanges.entries) {
        final key = entry.key?.toString().trim() ?? '';
        if (key.isEmpty) continue;
        final value = _formatChangeValue(entry.value);
        parsedChanges.add(
          AuditEventChangeModel(
            field: key,
            label: _humanizeField(key),
            displayValue: value,
          ),
        );
      }
    }

    return AuditEventModel(
      id: _str(json['id']),
      createdAt: _str(json['created_at']),
      dateBs: _str(json['date_bs']),
      time: _str(json['time']),
      action: _str(json['action']),
      module: _str(json['module']),
      objectType: _str(json['object_type']),
      objectId: _str(json['object_id']),
      objectLabel: _str(json['object_label']),
      changes: List<AuditEventChangeModel>.unmodifiable(parsedChanges),
      reason: _str(json['reason']),
      actor: _nullableStr(json['actor']),
      actorName: _str(json['actor_name']),
      actorEmail: _str(json['actor_email']),
      ip: _nullableStr(json['ip']),
      userAgent: _str(json['user_agent']),
    );
  }

  final String id;
  final String createdAt;
  final String dateBs;
  final String time;
  final String action;
  final String module;
  final String objectType;
  final String objectId;
  final String objectLabel;
  final List<AuditEventChangeModel> changes;
  final String reason;
  final String? actor;
  final String actorName;
  final String actorEmail;
  final String? ip;
  final String userAgent;

  String get actionLabel => actionLabelFor(action);

  StatusTone get actionTone => actionToneFor(action);

  String get resolvedRecordLabel {
    if (objectLabel.isNotEmpty) return objectLabel;
    if (objectType.isNotEmpty) return objectType;
    return objectId;
  }

  static String actionLabelFor(String rawAction) {
    final normalized = rawAction.trim().toLowerCase();
    return switch (normalized) {
      'create' => 'Created',
      'update' => 'Updated',
      'delete' => 'Deleted',
      'view' => 'Viewed',
      'merge' => 'Merged',
      'export' => 'Exported',
      'support' => 'Support',
      _ => normalized.isNotEmpty
          ? normalized[0].toUpperCase() + normalized.substring(1)
          : '',
    };
  }

  static StatusTone actionToneFor(String rawAction) {
    return switch (rawAction.trim().toLowerCase()) {
      'create' => StatusTone.success,
      'update' => StatusTone.info,
      'delete' => StatusTone.danger,
      'merge' => StatusTone.warning,
      'export' => StatusTone.info,
      'support' => StatusTone.warning,
      'view' => StatusTone.neutral,
      _ => StatusTone.neutral,
    };
  }

  static String moduleLabelFor(String rawModule) {
    final cleaned = rawModule.trim().replaceAll('_', ' ');
    if (cleaned.isEmpty) return '';
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }
}

@immutable
class AuditEventsResponseModel {
  const AuditEventsResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory AuditEventsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => AuditEventModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList(growable: false)
        : const <AuditEventModel>[];

    return AuditEventsResponseModel(
      count: _int(json['count']),
      next: _nullableStr(json['next']),
      previous: _nullableStr(json['previous']),
      results: results,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<AuditEventModel> results;

  bool get hasNext => next != null && next!.isNotEmpty;
}
