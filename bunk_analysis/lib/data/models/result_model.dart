class SemesterSummary {
  final String degree;
  final String examNo; // "D-2026-1"
  final String examName; // "Fourth Semester"
  final String examDate; // "MAY 2026"
  final String resultDate;
  final String overallClass; // "Pass"

  const SemesterSummary({
    this.degree = '',
    required this.examNo,
    required this.examName,
    required this.examDate,
    required this.resultDate,
    required this.overallClass,
  });

  factory SemesterSummary.fromJson(Map<String, dynamic> json) {
    final examNameRaw = (json['examname'] as String? ?? '').replaceAll(
      '<br>',
      ' — ',
    );
    return SemesterSummary(
      degree: json['degree']?.toString().trim() ?? '',
      examNo: (json['examno'] ?? json['year'] ?? '').toString(),
      examName: examNameRaw,
      examDate: json['examdate'] ?? '',
      resultDate: json['resultdate'] ?? '',
      overallClass: json['class'] ?? '',
    );
  }
}

class SubjectResult {
  final String subjectName;
  final String subjectCode;
  final int? seeMarks;
  final int? cieMarks;
  final int? reportedTotal;
  final bool isPractical;

  const SubjectResult({
    required this.subjectName,
    required this.subjectCode,
    this.seeMarks,
    this.cieMarks,
    this.reportedTotal,
    required this.isPractical,
  });

  int? get total =>
      reportedTotal ??
      (seeMarks == null && cieMarks == null
          ? null
          : (seeMarks ?? 0) + (cieMarks ?? 0));
}
