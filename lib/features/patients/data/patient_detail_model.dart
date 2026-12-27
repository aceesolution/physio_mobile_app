class PatientConsentModel {
  const PatientConsentModel({
    required this.kind,
    required this.given,
    required this.createdAt,
  });

  factory PatientConsentModel.fromJson(Map<String, dynamic> json) {
    return PatientConsentModel(
      kind: (json['kind'] as String?)?.trim() ?? '',
      given: json['given'] == true,
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
    );
  }

  final String kind;
  final bool given;
  final String createdAt;

  String get displayLabel {
    if (kind.isEmpty) return '';
    return kind
        .split('_')
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              part[0].toUpperCase() +
              (part.length > 1 ? part.substring(1).toLowerCase() : ''),
        )
        .join(' ');
  }
}

class PatientDetailModel {
  const PatientDetailModel({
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
    required this.altPhone,
    required this.email,
    required this.province,
    required this.municipality,
    required this.tole,
    required this.emergencyName,
    required this.emergencyRelation,
    required this.emergencyPhone,
    required this.occupation,
    required this.citizenshipNo,
    required this.bloodGroup,
    required this.maritalStatus,
    required this.branchName,
    required this.referredSource,
    required this.referredBy,
    required this.referringDoctorName,
    required this.notes,
    required this.consents,
    required this.createdAt,
    required this.updatedAt,
    this.age,
    this.assignedPhysio,
    this.dob,
    this.ageYears,
    this.ward,
    this.branch,
    this.referringDoctor,
    this.priceCategory,
  });

  factory PatientDetailModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags
              .whereType<String>()
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList()
        : <String>[];

    final rawConsents = json['consents'];
    final parsedConsents = rawConsents is List
        ? rawConsents
              .whereType<Map>()
              .map(
                (item) => PatientConsentModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <PatientConsentModel>[];

    return PatientDetailModel(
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
      dob: (json['dob'] as String?)?.trim(),
      ageYears: json['age_years'] is num
          ? (json['age_years'] as num).toInt()
          : null,
      altPhone: (json['alt_phone'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      province: (json['province'] as String?)?.trim() ?? '',
      municipality: (json['municipality'] as String?)?.trim() ?? '',
      ward: json['ward'] is num ? (json['ward'] as num).toInt() : null,
      tole: (json['tole'] as String?)?.trim() ?? '',
      emergencyName: (json['emergency_name'] as String?)?.trim() ?? '',
      emergencyRelation: (json['emergency_relation'] as String?)?.trim() ?? '',
      emergencyPhone: (json['emergency_phone'] as String?)?.trim() ?? '',
      occupation: (json['occupation'] as String?)?.trim() ?? '',
      citizenshipNo: (json['citizenship_no'] as String?)?.trim() ?? '',
      bloodGroup: (json['blood_group'] as String?)?.trim() ?? '',
      maritalStatus: (json['marital_status'] as String?)?.trim() ?? '',
      branch: (json['branch'] as String?)?.trim(),
      branchName: (json['branch_name'] as String?)?.trim() ?? '',
      referredSource: (json['referred_source'] as String?)?.trim() ?? '',
      referredBy: (json['referred_by'] as String?)?.trim() ?? '',
      referringDoctor: (json['referring_doctor'] as String?)?.trim(),
      referringDoctorName:
          (json['referring_doctor_name'] as String?)?.trim() ?? '',
      priceCategory: (json['price_category'] as String?)?.trim(),
      notes: (json['notes'] as String?)?.trim() ?? '',
      consents: parsedConsents,
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
      updatedAt: (json['updated_at'] as String?)?.trim() ?? '',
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
  final String? dob;
  final int? ageYears;
  final String altPhone;
  final String email;
  final String province;
  final String municipality;
  final int? ward;
  final String tole;
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final String occupation;
  final String citizenshipNo;
  final String bloodGroup;
  final String maritalStatus;
  final String? branch;
  final String branchName;
  final String referredSource;
  final String referredBy;
  final String? referringDoctor;
  final String referringDoctorName;
  final String? priceCategory;
  final String notes;
  final List<PatientConsentModel> consents;
  final String createdAt;
  final String updatedAt;

  String get ageGenderLabel {
    final effectiveAge = age ?? ageYears;
    final genderCode = switch (gender.toLowerCase()) {
      'male' => 'M',
      'female' => 'F',
      'other' => 'O',
      _ => gender.isNotEmpty ? gender[0].toUpperCase() : '',
    };
    if (effectiveAge != null && genderCode.isNotEmpty) {
      return '$effectiveAge $genderCode';
    }
    if (effectiveAge != null) return '$effectiveAge';
    return genderCode;
  }

  String get fullAddress {
    final parts = <String>[
      if (tole.isNotEmpty) tole,
      if (municipality.isNotEmpty)
        (ward != null ? '$municipality-$ward' : municipality),
      if (district.isNotEmpty) district,
      if (province.isNotEmpty) province,
    ];
    return parts.join(', ');
  }
}
