class ConditionModel {
  const ConditionModel({
    required this.id,
    required this.name,
    required this.nameNe,
    required this.slug,
    required this.bodyRegion,
    required this.category,
    required this.icd10,
    required this.summary,
    required this.isPublic,
    required this.active,
    required this.templateCount,
  });

  factory ConditionModel.fromJson(Map<String, dynamic> json) {
    return ConditionModel(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      nameNe: (json['name_ne'] as String?)?.trim() ?? '',
      slug: (json['slug'] as String?)?.trim() ?? '',
      bodyRegion: (json['body_region'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      icd10: (json['icd10'] as String?)?.trim() ?? '',
      summary: (json['summary'] as String?)?.trim() ?? '',
      isPublic: json['is_public'] == true,
      active: json['active'] != false,
      templateCount: json['template_count'] is num
          ? (json['template_count'] as num).toInt()
          : 0,
    );
  }

  final String id;
  final String name;
  final String nameNe;
  final String slug;
  final String bodyRegion;
  final String category;
  final String icd10;
  final String summary;
  final bool isPublic;
  final bool active;
  final int templateCount;

  String get bodyRegionLabel => formatBodyRegion(bodyRegion);

  String get categoryLabel => formatCategory(category);

  String get metaLabel {
    if (icd10.isNotEmpty) {
      return '$bodyRegionLabel · $icd10';
    }
    return bodyRegionLabel;
  }

  static String formatBodyRegion(String raw) {
    final key = raw.trim().toLowerCase();
    return switch (key) {
      'cervical' => 'Cervical spine',
      'thoracic' => 'Thoracic spine',
      'lumbar' => 'Lumbar spine',
      'shoulder' => 'Shoulder',
      'elbow' => 'Elbow',
      'wrist_hand' => 'Wrist & hand',
      'hip' => 'Hip',
      'knee' => 'Knee',
      'ankle_foot' => 'Ankle & foot',
      'head_face' => 'Head & face',
      'pelvic' => 'Pelvic health',
      'neuro' => 'Neuro',
      'cardio_resp' => 'Cardio-respiratory',
      'general' => 'General',
      _ => _titleizeSlug(raw),
    };
  }

  static String formatCategory(String raw) {
    final key = raw.trim().toLowerCase();
    return switch (key) {
      'ortho' => 'Ortho',
      'sports' => 'Sports',
      'neuro' => 'Neuro',
      'geriatric' => 'Geriatric',
      'pediatric' => 'Pediatric',
      'womens' => "Women's health",
      'cardio_pulmonary' => 'Cardio-pulmonary',
      _ => _titleizeSlug(raw),
    };
  }

  static String _titleizeSlug(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '—';
    return trimmed
        .split(RegExp(r'[_-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
