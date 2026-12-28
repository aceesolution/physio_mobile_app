class AppointmentOptionsModel {
  const AppointmentOptionsModel({
    required this.kinds,
    required this.slotMinutes,
    required this.physios,
    required this.branches,
    required this.today,
    required this.todayBs,
  });

  factory AppointmentOptionsModel.fromJson(Map<String, dynamic> json) {
    final rawKinds = json['kinds'];
    final kinds = rawKinds is List
        ? rawKinds
              .whereType<Map>()
              .map(
                (item) => AppointmentKindOptionModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <AppointmentKindOptionModel>[];

    final rawPhysios = json['physios'];
    final physios = rawPhysios is List
        ? rawPhysios
              .whereType<Map>()
              .map(
                (item) => AppointmentPhysioOptionModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <AppointmentPhysioOptionModel>[];

    final rawBranches = json['branches'];
    final branches = rawBranches is List
        ? rawBranches
              .whereType<Map>()
              .map(
                (item) => AppointmentBranchOptionModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <AppointmentBranchOptionModel>[];

    return AppointmentOptionsModel(
      kinds: kinds,
      slotMinutes: json['slot_minutes'] is num
          ? (json['slot_minutes'] as num).toInt()
          : 0,
      physios: physios,
      branches: branches,
      today: (json['today'] as String?)?.trim() ?? '',
      todayBs: (json['today_bs'] as String?)?.trim() ?? '',
    );
  }

  final List<AppointmentKindOptionModel> kinds;
  final int slotMinutes;
  final List<AppointmentPhysioOptionModel> physios;
  final List<AppointmentBranchOptionModel> branches;
  final String today;
  final String todayBs;

  AppointmentBranchOptionModel? get mainBranch {
    if (branches.isEmpty) return null;
    for (final branch in branches) {
      if (branch.isMain) return branch;
    }
    return branches.first;
  }
}

class AppointmentKindOptionModel {
  const AppointmentKindOptionModel({
    required this.value,
    required this.label,
    required this.minutes,
  });

  factory AppointmentKindOptionModel.fromJson(Map<String, dynamic> json) {
    return AppointmentKindOptionModel(
      value: (json['value'] as String?)?.trim() ?? '',
      label: (json['label'] as String?)?.trim() ?? '',
      minutes: json['minutes'] is num ? (json['minutes'] as num).toInt() : 0,
    );
  }

  final String value;
  final String label;
  final int minutes;
}

class AppointmentPhysioOptionModel {
  const AppointmentPhysioOptionModel({required this.id, required this.name});

  factory AppointmentPhysioOptionModel.fromJson(Map<String, dynamic> json) {
    return AppointmentPhysioOptionModel(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String name;
}

class AppointmentBranchOptionModel {
  const AppointmentBranchOptionModel({
    required this.id,
    required this.name,
    required this.isMain,
  });

  factory AppointmentBranchOptionModel.fromJson(Map<String, dynamic> json) {
    return AppointmentBranchOptionModel(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      isMain: json['is_main'] == true,
    );
  }

  final String id;
  final String name;
  final bool isMain;
}
