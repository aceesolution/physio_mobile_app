import 'package:flutter/foundation.dart';

import '../../../app/theme/app_colors.dart';

/// Pure presentation view model for a single campaign row on `CampaignsPage`.
@immutable
class CampaignListItem {
  const CampaignListItem({
    required this.id,
    required this.name,
    this.subject = '',
    this.statusLabel = '',
    this.statusTone = StatusTone.neutral,
  });

  final String id;
  final String name;
  final String subject;
  final String statusLabel;
  final StatusTone statusTone;
}

/// Form payload emitted by `CampaignFormSheet`.
@immutable
class CampaignFormData {
  const CampaignFormData({
    required this.name,
    required this.subject,
    required this.message,
    this.templateId,
    this.audienceId,
  });

  final String? templateId;
  final String name;
  final String subject;
  final String message;
  final String? audienceId;
}

/// Optional preset template passed into `CampaignFormSheet` to autofill fields.
@immutable
class CampaignTemplateItem {
  const CampaignTemplateItem({
    required this.key,
    required this.title,
    required this.subject,
    required this.body,
  });

  final String key;
  final String title;
  final String subject;
  final String body;
}
