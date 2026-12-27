class PatientsResponseModel {
  const PatientsResponseModel({
    required this.count,
    required this.results,
    this.next,
    this.previous,
  });

  factory PatientsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final patients = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => PatientModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <PatientModel>[];

    return PatientsResponseModel(
      count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      next: json['next'] is String ? json['next'] as String : null,
      previous: json['previous'] is String ? json['previous'] as String : null,
      results: patients,
    );
  }

  final int count;
  final String? next;
  final String? previous;
  final List<PatientModel> results;
}

class PatientModel {
  const PatientModel({
    required this.id,
    required this.patientCode,
    required this.fullName,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.phone,
    required this.district,
    required this.assignedPhysioName,
    required this.registeredOn,
    required this.registeredBs,
    required this.tags,
    this.age,
    this.assignedPhysio,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags
              .whereType<String>()
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList()
        : <String>[];

    return PatientModel(
      id: (json['id'] as String?)?.trim() ?? '',
      patientCode: (json['patient_code'] as String?)?.trim() ?? '',
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      firstName: (json['first_name'] as String?)?.trim() ?? '',
      lastName: (json['last_name'] as String?)?.trim() ?? '',
      gender: (json['gender'] as String?)?.trim() ?? '',
      age: json['age'] is num ? (json['age'] as num).toInt() : null,
      phone: (json['phone'] as String?)?.trim() ?? '',
      district: (json['district'] as String?)?.trim() ?? '',
      assignedPhysio: (json['assigned_physio'] as String?)?.trim(),
      assignedPhysioName:
          (json['assigned_physio_name'] as String?)?.trim() ?? '',
      registeredOn: (json['registered_on'] as String?)?.trim() ?? '',
      registeredBs: (json['registered_bs'] as String?)?.trim() ?? '',
      tags: parsedTags,
    );
  }

  final String id;
  final String patientCode;
  final String fullName;
  final String firstName;
  final String lastName;
  final String gender;
  final int? age;
  final String phone;
  final String district;
  final String? assignedPhysio;
  final String assignedPhysioName;
  final String registeredOn;
  final String registeredBs;
  final List<String> tags;

  String get ageGenderLabel {
    final genderCode = switch (gender.toLowerCase()) {
      'male' => 'M',
      'female' => 'F',
      'other' => 'O',
      _ => gender.isNotEmpty ? gender[0].toUpperCase() : '',
    };
    if (age != null && genderCode.isNotEmpty) return '$age $genderCode';
    if (age != null) return '$age';
    return genderCode;
  }
}
