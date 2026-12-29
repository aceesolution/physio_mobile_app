class AppointmentRequestsResponseModel {
  const AppointmentRequestsResponseModel({
    required this.newCount,
    required this.results,
  });

  factory AppointmentRequestsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = rawResults is List
        ? rawResults
              .whereType<Map>()
              .map(
                (item) => item is Map<String, dynamic>
                    ? item
                    : Map<String, dynamic>.from(item),
              )
              .toList()
        : const <Map<String, dynamic>>[];

    return AppointmentRequestsResponseModel(
      newCount: json['new'] is num ? (json['new'] as num).toInt() : 0,
      results: results,
    );
  }

  final int newCount;
  final List<Map<String, dynamic>> results;
}
