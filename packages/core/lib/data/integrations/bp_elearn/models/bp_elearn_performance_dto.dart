/// Flexible value wrapper for fields that may arrive as either a number or text
/// (e.g., `"AB"`, `"-"`, or raw Screening Test values).
class PerformanceValue {
  final String? raw;
  final double? numeric;

  const PerformanceValue({this.raw, this.numeric});

  bool get isText => raw != null && numeric == null;

  factory PerformanceValue.fromJson(dynamic json) {
    if (json == null) return const PerformanceValue();
    if (json is num) {
      return PerformanceValue(raw: json.toString(), numeric: json.toDouble());
    }
    final str = json.toString();
    return PerformanceValue(raw: str, numeric: double.tryParse(str));
  }

  static PerformanceValue? fromNullableJson(dynamic json) {
    if (json == null) return null;
    return PerformanceValue.fromJson(json);
  }
}

class PerformanceStudentDto {
  final String? studentNo;
  final String? name;

  const PerformanceStudentDto({this.studentNo, this.name});

  factory PerformanceStudentDto.fromJson(Map<String, dynamic> json) {
    return PerformanceStudentDto(
      studentNo: json['studentno']?.toString(),
      name: json['name']?.toString(),
    );
  }
}

class PerformanceFiltersData {
  final PerformanceStudentDto? student;
  final List<String> types;
  final String? type;
  final List<int> years;
  final PerformanceValue? year;
  final Map<String, String> subjects;
  final List<int> months;
  final int pageSize;

  const PerformanceFiltersData({
    this.student,
    this.types = const [],
    this.type,
    this.years = const [],
    this.year,
    this.subjects = const {},
    this.months = const [],
    this.pageSize = 5,
  });

  int? get resolvedYear =>
      year?.numeric?.toInt() ??
      int.tryParse(year?.raw ?? '') ??
      years.firstOrNull;

  factory PerformanceFiltersData.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'];
    final subjects = <String, String>{};
    if (rawSubjects is Map) {
      for (final entry in rawSubjects.entries) {
        subjects[entry.key.toString()] = entry.value?.toString() ?? '';
      }
    }

    return PerformanceFiltersData(
      student: json['student'] is Map
          ? PerformanceStudentDto.fromJson(
              Map<String, dynamic>.from(json['student'] as Map),
            )
          : null,
      types: _parseStringList(json['types']),
      type: json['type']?.toString(),
      years: _parseIntList(json['years']),
      year: PerformanceValue.fromNullableJson(json['year']),
      subjects: subjects,
      months: _parseIntList(json['months']),
      pageSize: _parseInt(json['page_size']) ?? 5,
    );
  }
}

class PerformanceOverviewData {
  final PerformanceDashboardData? dashboard;
  final PerformanceLeaderboardData? leaderboard;
  final PerformanceSubjectBoardData? subjectboard;
  final PerformanceHistoryData? history;

  const PerformanceOverviewData({
    this.dashboard,
    this.leaderboard,
    this.subjectboard,
    this.history,
  });

  factory PerformanceOverviewData.fromJson(Map<String, dynamic> json) {
    return PerformanceOverviewData(
      dashboard: json['dashboard'] is Map
          ? PerformanceDashboardData.fromJson(
              Map<String, dynamic>.from(json['dashboard'] as Map),
            )
          : null,
      leaderboard: json['leaderboard'] is Map
          ? PerformanceLeaderboardData.fromJson(
              Map<String, dynamic>.from(json['leaderboard'] as Map),
            )
          : null,
      subjectboard: json['subjectboard'] is Map
          ? PerformanceSubjectBoardData.fromJson(
              Map<String, dynamic>.from(json['subjectboard'] as Map),
            )
          : null,
      history: json['history'] is Map
          ? PerformanceHistoryData.fromJson(
              Map<String, dynamic>.from(json['history'] as Map),
            )
          : null,
    );
  }
}

class PerformanceDashboardData {
  final PerformanceSummary? summary;
  final PerformanceTrend? trend;
  final PerformanceRank? rank;
  final List<PerformanceFocus> focus;

  const PerformanceDashboardData({
    this.summary,
    this.trend,
    this.rank,
    this.focus = const [],
  });

  factory PerformanceDashboardData.fromJson(Map<String, dynamic> json) {
    final rawFocus = json['focus'];
    return PerformanceDashboardData(
      summary: json['summary'] is Map
          ? PerformanceSummary.fromJson(
              Map<String, dynamic>.from(json['summary'] as Map),
            )
          : null,
      trend: json['trend'] is Map
          ? PerformanceTrend.fromJson(
              Map<String, dynamic>.from(json['trend'] as Map),
            )
          : null,
      rank: json['rank'] is Map
          ? PerformanceRank.fromJson(
              Map<String, dynamic>.from(json['rank'] as Map),
            )
          : null,
      focus: rawFocus is List
          ? rawFocus
                .whereType<Map>()
                .map(
                  (e) =>
                      PerformanceFocus.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
    );
  }
}

class PerformanceSummary {
  final int totalExams;
  final double? bestScore;
  final double? bestMax;
  final String? bestDate;
  final double? avgScore;
  final double? avgPercent;
  final int? bestRank;
  final int? bestRankOutOf;

  const PerformanceSummary({
    this.totalExams = 0,
    this.bestScore,
    this.bestMax,
    this.bestDate,
    this.avgScore,
    this.avgPercent,
    this.bestRank,
    this.bestRankOutOf,
  });

  factory PerformanceSummary.fromJson(Map<String, dynamic> json) {
    return PerformanceSummary(
      totalExams: _parseInt(json['total_exams']) ?? 0,
      bestScore: _parseDouble(json['best_score']),
      bestMax: _parseDouble(json['best_max']),
      bestDate: json['best_date']?.toString(),
      avgScore: _parseDouble(json['avg_score']),
      avgPercent: _parseDouble(json['avg_percent']),
      bestRank: _parseInt(json['best_rank']),
      bestRankOutOf: _parseInt(json['best_rank_outof']),
    );
  }
}

class PerformanceTrend {
  final List<String> labels;
  final List<double?> student;
  final List<double?> topper;
  final List<PerformanceTrendMeta> meta;

  const PerformanceTrend({
    this.labels = const [],
    this.student = const [],
    this.topper = const [],
    this.meta = const [],
  });

  factory PerformanceTrend.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['meta'];
    return PerformanceTrend(
      labels: _parseStringList(json['labels']),
      student: _parseNullableDoubleList(json['student']),
      topper: _parseNullableDoubleList(json['topper']),
      meta: rawMeta is List
          ? rawMeta
                .whereType<Map>()
                .map(
                  (e) => PerformanceTrendMeta.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class PerformanceTrendMeta {
  final String? examName;
  final double? mark;
  final double? topper;
  final double? max;

  const PerformanceTrendMeta({this.examName, this.mark, this.topper, this.max});

  factory PerformanceTrendMeta.fromJson(Map<String, dynamic> json) {
    return PerformanceTrendMeta(
      examName: json['examname']?.toString(),
      mark: _parseDouble(json['mark']),
      topper: _parseDouble(json['topper']),
      max: _parseDouble(json['max']),
    );
  }
}

class PerformanceRank {
  final int? bestRank;
  final int? appeared;
  final double? percentile;

  const PerformanceRank({this.bestRank, this.appeared, this.percentile});

  factory PerformanceRank.fromJson(Map<String, dynamic> json) {
    return PerformanceRank(
      bestRank: _parseInt(json['best_rank']),
      appeared: _parseInt(json['appeared']),
      percentile: _parseDouble(json['percentile']),
    );
  }
}

class PerformanceFocus {
  final String? subject;
  final String? subjectName;
  final String? name;
  final String? key;
  final double? percent;
  final String? priority;
  final String? priorityLabel;
  final String? note;
  final double? avg;
  final double? avgMax;
  final double? topperAvg;
  final double? topperPercent;
  final List<PerformanceFocusPoint> points;

  const PerformanceFocus({
    this.subject,
    this.subjectName,
    this.name,
    this.key,
    this.percent,
    this.priority,
    this.priorityLabel,
    this.note,
    this.avg,
    this.avgMax,
    this.topperAvg,
    this.topperPercent,
    this.points = const [],
  });

  String get displayName => subjectName ?? subject ?? name ?? key ?? '';

  factory PerformanceFocus.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'];
    return PerformanceFocus(
      subject: json['subject']?.toString(),
      subjectName: json['subject_name']?.toString(),
      name: json['name']?.toString(),
      key: json['key']?.toString(),
      percent: _parseDouble(json['percent']),
      priority: json['priority']?.toString(),
      priorityLabel: json['prioritylabel']?.toString(),
      note: json['note']?.toString(),
      avg: _parseDouble(json['avg']),
      avgMax: _parseDouble(json['avg_max']),
      topperAvg: _parseDouble(json['topper_avg']),
      topperPercent: _parseDouble(json['topper_percent']),
      points: rawPoints is List
          ? rawPoints
                .whereType<Map>()
                .map(
                  (e) => PerformanceFocusPoint.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class PerformanceFocusPoint {
  final String? label;
  final double? value;
  final double? topper;
  final double? mark;
  final double? max;

  const PerformanceFocusPoint({
    this.label,
    this.value,
    this.topper,
    this.mark,
    this.max,
  });

  factory PerformanceFocusPoint.fromJson(Map<String, dynamic> json) {
    return PerformanceFocusPoint(
      label: json['label']?.toString(),
      value: _parseDouble(json['value']),
      topper: _parseDouble(json['topper']),
      mark: _parseDouble(json['mark']),
      max: _parseDouble(json['max']),
    );
  }
}

class PerformanceLeaderboardData {
  final List<PerformanceLeaderboardRow> data;
  final String? comparisonSubject;
  final String? comparisonSubjectLabel;
  final double? avgGap;

  const PerformanceLeaderboardData({
    this.data = const [],
    this.comparisonSubject,
    this.comparisonSubjectLabel,
    this.avgGap,
  });

  factory PerformanceLeaderboardData.fromJson(Map<String, dynamic> json) {
    final rawRows = json['data'];
    return PerformanceLeaderboardData(
      data: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map(
                  (e) => PerformanceLeaderboardRow.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      comparisonSubject: json['comparison_subject']?.toString(),
      comparisonSubjectLabel: json['comparison_subject_label']?.toString(),
      avgGap: _parseDouble(json['avg_gap']),
    );
  }
}

class PerformanceLeaderboardRow {
  final String? date;
  final double? score;
  final double? topper;
  final double? outOf;
  final double? gap;
  final double? gapPercent;
  final double? progress;
  final PerformanceValue? physics;
  final PerformanceValue? chemistry;
  final PerformanceValue? biology;
  final PerformanceValue? maths;
  final PerformanceValue? comparisonSubject;
  final String? grade;
  final int? rank;
  final int? appeared;

  const PerformanceLeaderboardRow({
    this.date,
    this.score,
    this.topper,
    this.outOf,
    this.gap,
    this.gapPercent,
    this.progress,
    this.physics,
    this.chemistry,
    this.biology,
    this.maths,
    this.comparisonSubject,
    this.grade,
    this.rank,
    this.appeared,
  });

  factory PerformanceLeaderboardRow.fromJson(Map<String, dynamic> json) {
    return PerformanceLeaderboardRow(
      date: json['date']?.toString(),
      score: _parseDouble(json['score']),
      topper: _parseDouble(json['topper']),
      outOf: _parseDouble(json['outof']),
      gap: _parseDouble(json['gap']),
      gapPercent: _parseDouble(json['gap_percent']),
      progress: _parseDouble(json['progress']),
      physics: PerformanceValue.fromNullableJson(json['physics']),
      chemistry: PerformanceValue.fromNullableJson(json['chemistry']),
      biology: PerformanceValue.fromNullableJson(json['biology']),
      maths: PerformanceValue.fromNullableJson(json['maths']),
      comparisonSubject: PerformanceValue.fromNullableJson(
        json['comparison_subject'],
      ),
      grade: json['grade']?.toString(),
      rank: _parseInt(json['rank']),
      appeared: _parseInt(json['appeared']),
    );
  }
}

class PerformanceSubjectBoardData {
  final List<PerformanceSubjectColumn> columns;
  final List<PerformanceSubjectBoardRow> data;

  const PerformanceSubjectBoardData({
    this.columns = const [],
    this.data = const [],
  });

  factory PerformanceSubjectBoardData.fromJson(Map<String, dynamic> json) {
    final rawCols = json['columns'];
    final rawRows = json['data'];
    return PerformanceSubjectBoardData(
      columns: rawCols is List
          ? rawCols
                .whereType<Map>()
                .map(
                  (e) => PerformanceSubjectColumn.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      data: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map(
                  (e) => PerformanceSubjectBoardRow.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class PerformanceSubjectColumn {
  final String? key;
  final String? label;
  final double? max;

  const PerformanceSubjectColumn({this.key, this.label, this.max});

  factory PerformanceSubjectColumn.fromJson(Map<String, dynamic> json) {
    return PerformanceSubjectColumn(
      key: json['key']?.toString(),
      label: json['label']?.toString(),
      max: _parseDouble(json['max']),
    );
  }
}

class PerformanceSubjectBoardRow {
  final Map<String, PerformanceSubjectPart> parts;
  final double? score;
  final double? maxMarks;
  final double? topper;
  final double? gap;
  final double? gapMax;
  final String? date;
  final String? type;
  final String? grade;
  final int? rank;
  final int? appeared;

  const PerformanceSubjectBoardRow({
    this.parts = const {},
    this.score,
    this.maxMarks,
    this.topper,
    this.gap,
    this.gapMax,
    this.date,
    this.type,
    this.grade,
    this.rank,
    this.appeared,
  });

  factory PerformanceSubjectBoardRow.fromJson(Map<String, dynamic> json) {
    final rawParts = json['parts'];
    final parts = <String, PerformanceSubjectPart>{};
    if (rawParts is Map) {
      for (final entry in rawParts.entries) {
        if (entry.value is Map) {
          parts[entry.key.toString()] = PerformanceSubjectPart.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }
    return PerformanceSubjectBoardRow(
      parts: parts,
      score: _parseDouble(json['score']),
      maxMarks: _parseDouble(json['maxmarks']),
      topper: _parseDouble(json['topper']),
      gap: _parseDouble(json['gap']),
      gapMax: _parseDouble(json['gap_max']),
      date: json['date']?.toString(),
      type: json['type']?.toString(),
      grade: json['grade']?.toString(),
      rank: _parseInt(json['rank']),
      appeared: _parseInt(json['appeared']),
    );
  }
}

class PerformanceSubjectPart {
  final PerformanceValue? your;
  final PerformanceValue? topper;

  const PerformanceSubjectPart({this.your, this.topper});

  factory PerformanceSubjectPart.fromJson(Map<String, dynamic> json) {
    return PerformanceSubjectPart(
      your: PerformanceValue.fromNullableJson(json['your']),
      topper: PerformanceValue.fromNullableJson(json['topper']),
    );
  }
}

class PerformanceHistoryData {
  final List<PerformanceHistoryRow> data;
  final int total;
  final int page;
  final int pages;
  final int length;
  final int? from;
  final int? to;

  const PerformanceHistoryData({
    this.data = const [],
    this.total = 0,
    this.page = 1,
    this.pages = 1,
    this.length = 0,
    this.from,
    this.to,
  });

  factory PerformanceHistoryData.fromJson(Map<String, dynamic> json) {
    final rawRows = json['data'];
    return PerformanceHistoryData(
      data: rawRows is List
          ? rawRows
                .whereType<Map>()
                .map(
                  (e) => PerformanceHistoryRow.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : const [],
      total: _parseInt(json['total']) ?? 0,
      page: _parseInt(json['page']) ?? 1,
      pages: _parseInt(json['pages']) ?? 1,
      length: _parseInt(json['length']) ?? 0,
      from: _parseInt(json['from']),
      to: _parseInt(json['to']),
    );
  }
}

class PerformanceHistoryRow {
  final String? examId;
  final String? date;
  final String? examName;
  final String? type;
  final PerformanceValue? physics;
  final PerformanceValue? chemistry;
  final PerformanceValue? biology;
  final PerformanceValue? maths;
  final PerformanceValue? aptitude;
  final PerformanceValue? drawing;
  final PerformanceValue? p1;
  final PerformanceValue? p2;
  final double? total;
  final double? maxMarks;
  final double? highest;
  final double? percent;
  final String? grade;
  final int? rank;
  final int? appeared;
  final String? omr;
  final String? omrUrl;
  final String? eRight;
  final String? eWrong;
  final String? eAnswer;
  final String? eUnanswered;
  final String? eCancelled;
  final String? eIncorrect;
  final String? rollNo;
  final String? outOf;
  final String? eStatus;
  final String? scholarEarn;
  final String? remarks;

  const PerformanceHistoryRow({
    this.examId,
    this.date,
    this.examName,
    this.type,
    this.physics,
    this.chemistry,
    this.biology,
    this.maths,
    this.aptitude,
    this.drawing,
    this.p1,
    this.p2,
    this.total,
    this.maxMarks,
    this.highest,
    this.percent,
    this.grade,
    this.rank,
    this.appeared,
    this.omr,
    this.omrUrl,
    this.eRight,
    this.eWrong,
    this.eAnswer,
    this.eUnanswered,
    this.eCancelled,
    this.eIncorrect,
    this.rollNo,
    this.outOf,
    this.eStatus,
    this.scholarEarn,
    this.remarks,
  });

  bool get hasAnswerBreakdown {
    return [
      eRight,
      eWrong,
      eAnswer,
      eUnanswered,
      eCancelled,
      eIncorrect,
    ].any((v) => v != null && v.trim().isNotEmpty && v.trim() != '-');
  }

  String? get resolvedOmrUrl {
    final candidate =
        (omrUrl != null && omrUrl!.trim().isNotEmpty && omrUrl!.trim() != '-')
        ? omrUrl!.trim()
        : (omr != null && omr!.trim().isNotEmpty && omr!.trim() != '-')
        ? omr!.trim()
        : null;
    return candidate;
  }

  factory PerformanceHistoryRow.fromJson(Map<String, dynamic> json) {
    return PerformanceHistoryRow(
      examId: json['examid']?.toString(),
      date: json['date']?.toString(),
      examName: json['examname']?.toString(),
      type: json['type']?.toString(),
      physics: PerformanceValue.fromNullableJson(json['physics']),
      chemistry: PerformanceValue.fromNullableJson(json['chemistry']),
      biology: PerformanceValue.fromNullableJson(json['biology']),
      maths: PerformanceValue.fromNullableJson(json['maths']),
      aptitude: PerformanceValue.fromNullableJson(json['aptitude']),
      drawing: PerformanceValue.fromNullableJson(json['drawing']),
      p1: PerformanceValue.fromNullableJson(json['p1']),
      p2: PerformanceValue.fromNullableJson(json['p2']),
      total: _parseDouble(json['total']),
      maxMarks: _parseDouble(json['maxmarks']),
      highest: _parseDouble(json['highest']),
      percent: _parseDouble(json['percent']),
      grade: json['grade']?.toString(),
      rank: _parseInt(json['rank']),
      appeared: _parseInt(json['appeared']),
      omr: json['omr']?.toString(),
      omrUrl: json['omr_url']?.toString(),
      eRight: json['eright']?.toString(),
      eWrong: json['ewrong']?.toString(),
      eAnswer: json['eanswer']?.toString(),
      eUnanswered: json['eunanswer']?.toString(),
      eCancelled: json['ecancel']?.toString(),
      eIncorrect: json['eincorrect']?.toString(),
      rollNo: json['rollno']?.toString(),
      outOf: json['outof']?.toString(),
      eStatus: json['estatus']?.toString(),
      scholarEarn: json['scholarearn']?.toString(),
      remarks: json['remarks']?.toString(),
    );
  }
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

List<String> _parseStringList(dynamic value) {
  if (value is! List) return const [];
  return value.where((e) => e != null).map((e) => e.toString()).toList();
}

List<int> _parseIntList(dynamic value) {
  if (value is! List) return const [];
  return value.map(_parseInt).whereType<int>().toList();
}

List<double?> _parseNullableDoubleList(dynamic value) {
  if (value is! List) return const [];
  return value.map(_parseDouble).toList();
}
