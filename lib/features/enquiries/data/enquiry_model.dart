import '../../../app/theme/app_colors.dart';

class EnquiriesResponseModel {
  const EnquiriesResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory EnquiriesResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final items = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => EnquiryModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <EnquiryModel>[];

    return EnquiriesResponseModel(
      count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      next: json['next'] is String ? json['next'] as String : null,
      previous: json['previous'] is String ? json['previous'] as String : null,
      results: items,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<EnquiryModel> results;
}

class EnquiryModel {
  const EnquiryModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.message,
    required this.preferredDate,
    required this.page,
    required this.status,
    required this.createdAt,
  });

  factory EnquiryModel.fromJson(Map<String, dynamic> json) {
    return EnquiryModel(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      phone: (json['phone'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      message: (json['message'] as String?)?.trim() ?? '',
      preferredDate: (json['preferred_date'] as String?)?.trim() ?? '',
      page: (json['page'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? '',
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String name;
  final String phone;
  final String email;
  final String message;
  final String preferredDate;
  final String page;
  final String status;
  final String createdAt;

  String get statusLabel {
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return 'Unknown';
    return normalized
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  StatusTone get statusTone => switch (status.trim().toLowerCase()) {
    'new' => StatusTone.info,
    'contacted' => StatusTone.warning,
    'closed' => StatusTone.neutral,
    _ => StatusTone.neutral,
  };

  String get createdDateDisplay {
    if (createdAt.isEmpty) return '';
    final parsed = DateTime.tryParse(createdAt);
    if (parsed == null) return createdAt;
    final y = parsed.year.toString().padLeft(4, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final d = parsed.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
