import '../models/result_model.dart';

List<SubjectResult> parseSemesterResults(Map<String, dynamic> response) {
  final rows = response['body'];
  if (rows is! List) {
    final legacy = response['data'];
    if (legacy is Map<String, dynamic>) return parseSubjectResults(legacy);
    throw const FormatException('Missing semester results');
  }
  return rows.map((row) {
    if (row is! Map || row['subject'] is! String) {
      throw const FormatException('Invalid semester subject');
    }
    final subject = (row['subject'] as String).trim();
    // Only the spaced separator splits the code from the subject name.
    final split = subject.indexOf(' - ');
    final practical = row['mthprue']?.toString().trim() == 'Pr.';
    int? marks(String key) => int.tryParse(row[key]?.toString().trim() ?? '');
    return SubjectResult(
      subjectCode: split < 0 ? '' : subject.substring(0, split).trim(),
      subjectName: split < 0 ? subject : subject.substring(split + 3).trim(),
      isPractical: practical,
      cieMarks: marks('ia_exam'),
      seeMarks: marks('uni_exam') ?? (practical ? marks('viva_exam') : null),
      reportedTotal: marks('thtot'),
    );
  }).toList();
}

List<SubjectResult> parseSubjectResults(Map<String, dynamic> data) {
  final results = <SubjectResult>[];

  data.forEach((rawSubjectKey, components) {
    // "Linear Algebra and Its Applications [MA2005-1]"
    final match = RegExp(r'^(.+?)\s*\[(.+?)\]$').firstMatch(rawSubjectKey);
    final name = match?.group(1)?.trim() ?? rawSubjectKey;
    final code = match?.group(2)?.trim() ?? '';

    int? see;
    int? cie;
    bool isPractical = false;

    (components as Map<String, dynamic>).forEach((compCode, comp) {
      final c = comp as Map<String, dynamic>;
      final marks = int.tryParse(c['m']?.toString() ?? '');
      final status = c['s'] as String?;
      final thpr = c['thpr'] as String?;

      if (thpr == 'Pr.') isPractical = true;

      if (status == 'SEE' || status == 'PR') {
        see = marks;
      } else if (status == 'CIE') {
        cie = marks;
      }
    });

    results.add(
      SubjectResult(
        subjectName: name,
        subjectCode: code,
        seeMarks: see,
        cieMarks: cie,
        isPractical: isPractical,
      ),
    );
  });

  return results;
}
