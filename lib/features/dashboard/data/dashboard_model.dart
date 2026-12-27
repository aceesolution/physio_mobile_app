num _parseNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim()) ?? 0;
  return 0;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String _parseStr(dynamic value) => value is String ? value.trim() : '';

Map<String, dynamic> _asJsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const <String, dynamic>{};
}

class DashboardModel {
  const DashboardModel({
    required this.todayBs,
    required this.sections,
    required this.today,
    required this.money,
    required this.month,
    required this.mine,
    required this.alerts,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    final sections = rawSections is List
        ? rawSections
              .whereType<String>()
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList()
        : <String>[];

    final rawAlerts = json['alerts'];
    final alerts = rawAlerts is List
        ? rawAlerts
              .whereType<Map>()
              .map((e) => DashboardAlertModel.fromJson(_asJsonMap(e)))
              .toList()
        : <DashboardAlertModel>[];

    return DashboardModel(
      todayBs: _parseStr(json['today_bs']),
      sections: sections,
      today: DashboardTodayModel.fromJson(_asJsonMap(json['today'])),
      money: DashboardMoneyModel.fromJson(_asJsonMap(json['money'])),
      month: DashboardMonthModel.fromJson(_asJsonMap(json['month'])),
      mine: DashboardMineModel.fromJson(_asJsonMap(json['mine'])),
      alerts: alerts,
    );
  }

  final String todayBs;
  final List<String> sections;
  final DashboardTodayModel today;
  final DashboardMoneyModel money;
  final DashboardMonthModel month;
  final DashboardMineModel mine;
  final List<DashboardAlertModel> alerts;
}

class DashboardTodayCountsModel {
  const DashboardTodayCountsModel({
    required this.booked,
    required this.arrived,
    required this.inSession,
    required this.completed,
    required this.cancelled,
    required this.noShow,
  });

  factory DashboardTodayCountsModel.fromJson(Map<String, dynamic> json) {
    return DashboardTodayCountsModel(
      booked: _parseInt(json['booked']),
      arrived: _parseInt(json['arrived']),
      inSession: _parseInt(json['in_session']),
      completed: _parseInt(json['completed']),
      cancelled: _parseInt(json['cancelled']),
      noShow: _parseInt(json['no_show']),
    );
  }

  final int booked;
  final int arrived;
  final int inSession;
  final int completed;
  final int cancelled;
  final int noShow;
}

class DashboardTodayModel {
  const DashboardTodayModel({
    required this.counts,
    required this.total,
    required this.newPatients,
    required this.upcoming,
  });

  factory DashboardTodayModel.fromJson(Map<String, dynamic> json) {
    final rawUpcoming = json['upcoming'];
    final upcoming = rawUpcoming is List
        ? rawUpcoming
              .whereType<Map>()
              .map((e) => DashboardUpcomingItemModel.fromJson(_asJsonMap(e)))
              .toList()
        : <DashboardUpcomingItemModel>[];

    return DashboardTodayModel(
      counts: DashboardTodayCountsModel.fromJson(_asJsonMap(json['counts'])),
      total: _parseInt(json['total']),
      newPatients: _parseInt(json['new_patients']),
      upcoming: upcoming,
    );
  }

  final DashboardTodayCountsModel counts;
  final int total;
  final int newPatients;
  final List<DashboardUpcomingItemModel> upcoming;
}

class DashboardUpcomingItemModel {
  const DashboardUpcomingItemModel({
    required this.id,
    required this.patientName,
    required this.time,
    required this.status,
  });

  factory DashboardUpcomingItemModel.fromJson(Map<String, dynamic> json) {
    return DashboardUpcomingItemModel(
      id: _parseStr(json['id']),
      patientName: _parseStr(
        json['patient_name'] ?? json['name'] ?? json['patient'],
      ),
      time: _parseStr(json['time'] ?? json['start_time'] ?? json['slot']),
      status: _parseStr(json['status']),
    );
  }

  final String id;
  final String patientName;
  final String time;
  final String status;
}

class DashboardMoneyModel {
  const DashboardMoneyModel({
    required this.collected,
    required this.byMode,
    required this.billed,
    required this.duesCreated,
    required this.outstanding,
    required this.outstandingBills,
    required this.drafts,
  });

  factory DashboardMoneyModel.fromJson(Map<String, dynamic> json) {
    final rawByMode = _asJsonMap(json['by_mode']);
    final byMode = <String, num>{
      for (final entry in rawByMode.entries) entry.key: _parseNum(entry.value),
    };

    return DashboardMoneyModel(
      collected: _parseNum(json['collected']),
      byMode: byMode,
      billed: _parseNum(json['billed']),
      duesCreated: _parseNum(json['dues_created']),
      outstanding: _parseNum(json['outstanding']),
      outstandingBills: _parseInt(json['outstanding_bills']),
      drafts: _parseInt(json['drafts']),
    );
  }

  final num collected;
  final Map<String, num> byMode;
  final num billed;
  final num duesCreated;
  final num outstanding;
  final int outstandingBills;
  final int drafts;
}

class DashboardRankingItemModel {
  const DashboardRankingItemModel({required this.name, required this.count});

  factory DashboardRankingItemModel.fromJson(Map<String, dynamic> json) {
    return DashboardRankingItemModel(
      name: _parseStr(
        json['name'] ?? json['label'] ?? json['condition'] ?? json['title'],
      ),
      count: _parseInt(json['count'] ?? json['visits'] ?? json['total']),
    );
  }

  final String name;
  final int count;
}

class DashboardPhysioVisitsModel {
  const DashboardPhysioVisitsModel({required this.name, required this.visits});

  factory DashboardPhysioVisitsModel.fromJson(Map<String, dynamic> json) {
    return DashboardPhysioVisitsModel(
      name: _parseStr(json['name']),
      visits: _parseInt(json['visits']),
    );
  }

  final String name;
  final int visits;
}

class DashboardMonthModel {
  const DashboardMonthModel({
    required this.label,
    required this.previousLabel,
    required this.bsYear,
    required this.bsMonth,
    required this.previousBsYear,
    required this.previousBsMonth,
    required this.newPatients,
    required this.visits,
    required this.visitsPrevious,
    required this.topConditions,
    required this.physios,
    required this.topReferrers,
    required this.collected,
    required this.collectedPrevious,
  });

  factory DashboardMonthModel.fromJson(Map<String, dynamic> json) {
    List<DashboardRankingItemModel> parseRankings(dynamic raw) {
      if (raw is! List) return const <DashboardRankingItemModel>[];
      return raw
          .whereType<Map>()
          .map((e) => DashboardRankingItemModel.fromJson(_asJsonMap(e)))
          .where((item) => item.name.isNotEmpty)
          .toList();
    }

    final rawPhysios = json['physios'];
    final physios = rawPhysios is List
        ? rawPhysios
              .whereType<Map>()
              .map((e) => DashboardPhysioVisitsModel.fromJson(_asJsonMap(e)))
              .where((item) => item.name.isNotEmpty)
              .toList()
        : <DashboardPhysioVisitsModel>[];

    return DashboardMonthModel(
      label: _parseStr(json['label']),
      previousLabel: _parseStr(json['previous_label']),
      bsYear: _parseInt(json['bs_year']),
      bsMonth: _parseInt(json['bs_month']),
      previousBsYear: _parseInt(json['previous_bs_year']),
      previousBsMonth: _parseInt(json['previous_bs_month']),
      newPatients: _parseInt(json['new_patients']),
      visits: _parseInt(json['visits']),
      visitsPrevious: _parseInt(json['visits_previous']),
      topConditions: parseRankings(json['top_conditions']),
      physios: physios,
      topReferrers: parseRankings(json['top_referrers']),
      collected: _parseNum(json['collected']),
      collectedPrevious: _parseNum(json['collected_previous']),
    );
  }

  final String label;
  final String previousLabel;
  final int bsYear;
  final int bsMonth;
  final int previousBsYear;
  final int previousBsMonth;
  final int newPatients;
  final int visits;
  final int visitsPrevious;
  final List<DashboardRankingItemModel> topConditions;
  final List<DashboardPhysioVisitsModel> physios;
  final List<DashboardRankingItemModel> topReferrers;
  final num collected;
  final num collectedPrevious;
}

class DashboardMineModel {
  const DashboardMineModel({
    required this.visitsToday,
    required this.doneToday,
    required this.draftAssessments,
    required this.activeEpisodes,
    required this.sessionsThisMonth,
  });

  factory DashboardMineModel.fromJson(Map<String, dynamic> json) {
    return DashboardMineModel(
      visitsToday: _parseInt(json['visits_today']),
      doneToday: _parseInt(json['done_today']),
      draftAssessments: _parseInt(json['draft_assessments']),
      activeEpisodes: _parseInt(json['active_episodes']),
      sessionsThisMonth: _parseInt(json['sessions_this_month']),
    );
  }

  final int visitsToday;
  final int doneToday;
  final int draftAssessments;
  final int activeEpisodes;
  final int sessionsThisMonth;
}

class DashboardAlertModel {
  const DashboardAlertModel({
    required this.key,
    required this.count,
    required this.text,
    required this.href,
    required this.tone,
    required this.days,
    required this.more,
  });

  factory DashboardAlertModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final days = rawDays is List
        ? rawDays
              .whereType<String>()
              .map((d) => d.trim())
              .where((d) => d.isNotEmpty)
              .toList()
        : <String>[];

    return DashboardAlertModel(
      key: _parseStr(json['key']),
      count: _parseInt(json['count']),
      text: _parseStr(json['text']),
      href: _parseStr(json['href']),
      tone: _parseStr(json['tone']),
      days: days,
      more: json['more'] == true,
    );
  }

  final String key;
  final int count;
  final String text;
  final String href;
  final String tone;
  final List<String> days;
  final bool more;
}
