class RecallResponseModel {
  const RecallResponseModel({required this.records});

  factory RecallResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final body = data is Map<String, dynamic>
        ? data
        : data is Map
        ? Map<String, dynamic>.from(data)
        : json;
    final collection = data is List
        ? data
        : body['results'] ??
              body['recalls'] ??
              body['patients'] ??
              body['items'];
    if (collection is List) {
      return RecallResponseModel(
        records: collection
            .whereType<Map>()
            .map(
              (item) => RecallRecordModel.fromJson(
                item is Map<String, dynamic>
                    ? item
                    : Map<String, dynamic>.from(item),
              ),
            )
            .toList(growable: false),
      );
    }

    if (collection is Map) {
      final mapped = Map<String, dynamic>.from(collection);
      final recordEntries = mapped.entries
          .where((entry) => entry.value is Map)
          .toList(growable: false);
      return RecallResponseModel(
        records:
            (recordEntries.isNotEmpty
                    ? recordEntries.map(
                        (entry) => RecallRecordModel.fromJson(
                          Map<String, dynamic>.from(entry.value as Map),
                          fallbackId: entry.key,
                        ),
                      )
                    : mapped.entries.map(
                        (entry) => RecallRecordModel.fromJson(<String, dynamic>{
                          entry.key: entry.value,
                        }, fallbackId: entry.key),
                      ))
                .toList(growable: false),
      );
    }

    final nestedRecords = body.entries
        .where((entry) => entry.value is Map)
        .map(
          (entry) => RecallRecordModel.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
            fallbackId: entry.key,
          ),
        )
        .toList(growable: false);
    if (nestedRecords.isNotEmpty) {
      return RecallResponseModel(records: nestedRecords);
    }
    if (body.isEmpty) return const RecallResponseModel(records: []);
    return RecallResponseModel(
      records: <RecallRecordModel>[RecallRecordModel.fromJson(body)],
    );
  }

  final List<RecallRecordModel> records;
}

class RecallRecordModel {
  const RecallRecordModel({
    required this.id,
    required this.title,
    required this.details,
  });

  factory RecallRecordModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackId = '',
  }) {
    String firstText(Iterable<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
        if (value is num) return value.toString();
      }
      return '';
    }

    final title = firstText(<String>[
      'patient_name',
      'full_name',
      'name',
      'patient',
    ]);
    final id = firstText(<String>['id', 'patient_id']).isNotEmpty
        ? firstText(<String>['id', 'patient_id'])
        : fallbackId;
    final details = <String>[];
    for (final entry in json.entries) {
      if (<String>{
        'id',
        'patient_id',
        'patient_name',
        'full_name',
        'name',
        'patient',
      }.contains(entry.key)) {
        continue;
      }
      final value = entry.value;
      if (value is String && value.trim().isNotEmpty) {
        details.add('${entry.key}: ${value.trim()}');
      } else if (value is num || value is bool) {
        details.add('${entry.key}: $value');
      }
    }
    return RecallRecordModel(
      id: id,
      title: title.isNotEmpty
          ? title
          : id.isNotEmpty
          ? id
          : (details.isNotEmpty ? details.first : ''),
      details: details,
    );
  }

  final String id;
  final String title;
  final List<String> details;
}
