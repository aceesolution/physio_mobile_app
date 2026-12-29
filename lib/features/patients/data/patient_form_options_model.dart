class PatientFormSettingsModel {
  const PatientFormSettingsModel({
    required this.requiredFields,
    required this.seniorAge,
    required this.optionalFields,
  });

  factory PatientFormSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawRequired = json['required_fields'];
    final requiredList = rawRequired is List
        ? rawRequired
              .whereType<String>()
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList()
        : const <String>[];

    final rawOptional = json['optional_fields'];
    final optionalList = rawOptional is List
        ? rawOptional
              .whereType<String>()
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList()
        : const <String>[];

    return PatientFormSettingsModel(
      requiredFields: requiredList,
      seniorAge: json['senior_age'] is num
          ? (json['senior_age'] as num).toInt()
          : 0,
      optionalFields: optionalList,
    );
  }

  final List<String> requiredFields;
  final int seniorAge;
  final List<String> optionalFields;

  bool isRequired(String fieldKey) => requiredFields.contains(fieldKey);

  bool get hasRequiredOtherDetail =>
      isRequired('occupation') ||
      isRequired('citizenship_no') ||
      isRequired('blood_group');
}

class PatientPhysioOptionModel {
  const PatientPhysioOptionModel({required this.id, required this.name});

  factory PatientPhysioOptionModel.fromJson(Map<String, dynamic> json) {
    return PatientPhysioOptionModel(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String name;
}
