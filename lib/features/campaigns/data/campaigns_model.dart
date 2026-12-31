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

class CampaignModel {
  const CampaignModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.body,
    required this.audience,
    required this.months,
    required this.status,
    required this.sentByName,
    required this.recipients,
    required this.createdAt,
    this.sentAt,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: _str(json['id']),
      title: _str(json['title']),
      subject: _str(json['subject']),
      body: _str(json['body']),
      audience: _str(json['audience']),
      months: _int(json['months']),
      status: _str(json['status']),
      sentAt: _nullableStr(json['sent_at']),
      sentByName: _str(json['sent_by_name']),
      recipients: _int(json['recipients']),
      createdAt: _str(json['created_at']),
    );
  }

  final String id;
  final String title;
  final String subject;
  final String body;
  final String audience;
  final int months;
  final String status;
  final String? sentAt;
  final String sentByName;
  final int recipients;
  final String createdAt;

  bool get isDraft => status.trim().toLowerCase() == 'draft';

  String get statusLabel => switch (status.trim().toLowerCase()) {
    'draft' => 'Draft',
    'sending' => 'Sending',
    'sent' => 'Sent',
    _ => status.isNotEmpty
        ? status[0].toUpperCase() + status.substring(1)
        : '',
  };

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'sent' => StatusTone.success,
    'sending' => StatusTone.warning,
    'draft' => StatusTone.neutral,
    _ => StatusTone.neutral,
  };
}

class CampaignPresetModel {
  const CampaignPresetModel({
    required this.key,
    required this.title,
    required this.subject,
    required this.body,
  });

  factory CampaignPresetModel.fromJson(Map<String, dynamic> json) {
    return CampaignPresetModel(
      key: _str(json['key']),
      title: _str(json['title']),
      subject: _str(json['subject']),
      body: _str(json['body']),
    );
  }

  final String key;
  final String title;
  final String subject;
  final String body;
}

class CampaignPreviewModel {
  const CampaignPreviewModel({
    required this.recipients,
    required this.subject,
    required this.body,
  });

  factory CampaignPreviewModel.fromJson(Map<String, dynamic> json) {
    return CampaignPreviewModel(
      recipients: _int(json['recipients']),
      subject: _str(json['subject']),
      body: _str(json['body']),
    );
  }

  final int recipients;
  final String subject;
  final String body;
}
