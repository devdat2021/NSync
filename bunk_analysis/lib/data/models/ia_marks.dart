class IaSubject {
  final String name;
  final String code;
  final List<({String label, String score})> marks;

  const IaSubject({
    required this.name,
    required this.code,
    required this.marks,
  });
}

// Keep published scores as text so absences and fractional marks survive.
String _text(Object? value) =>
    value is String || value is num ? value.toString().trim() : '';

Map<String, dynamic> _fields(Object? row) {
  if (row is! Map<String, dynamic>) {
    throw const FormatException('Invalid IA row');
  }
  return row.map(
    (k, v) => MapEntry(k.toLowerCase().replaceAll(RegExp(r'[ _]'), ''), v),
  );
}

List<IaSubject> parseIaMarks(Map<String, dynamic> response) {
  final rows = response['data'] ?? response['body'];
  if (rows is! List) throw const FormatException('Missing IA subjects');
  final subjects = <(String, String), IaSubject>{};
  final numbered = RegExp(r'^f?(?:ia|cie|test)(\d+)(?:marks)?$');
  for (final raw in rows) {
    final row = _fields(raw);
    final name = _text(row['fsubname'] ?? row['subjectname'] ?? row['subject']);
    final code = _text(row['fsubcode'] ?? row['subjectcode'] ?? row['subcode']);
    if (name.isEmpty) throw const FormatException('Missing subject name');
    final subject = subjects.putIfAbsent((
      name,
      code,
    ), () => IaSubject(name: name, code: code, marks: []));
    final before = subject.marks.length;
    void add(String label, Object? value, [Object? max]) {
      final score = _text(value);
      final limit = _text(max);
      subject.marks.add((
        label: label,
        score: score.isEmpty
            ? '—'
            : limit.isEmpty
            ? score
            : '$score / $limit',
      ));
    }

    void readAssessment(Map<String, dynamic> item) {
      final label = _text(
        item['testname'] ??
            item['ianame'] ??
            item['assessment'] ??
            item['name'],
      );
      if (item.containsKey('marks') ||
          item.containsKey('obtained') ||
          item.containsKey('iamarks')) {
        add(
          label.isEmpty ? 'IA' : label,
          item['marks'] ?? item['obtained'] ?? item['iamarks'],
          item['maxmarks'] ?? item['max'],
        );
      }
    }

    final assessments = row['assessments'] ?? row['marks'] ?? row['iamarks'];
    if (assessments is List) {
      for (final item in assessments) {
        readAssessment(_fields(item));
      }
    } else if (assessments is Map) {
      assessments.forEach((key, value) => add(key.toString(), value));
    } else {
      readAssessment(row);
      for (final entry in row.entries) {
        final n = numbered.firstMatch(entry.key)?.group(1);
        if (n != null)
          add('IA $n', entry.value, row['max$n'] ?? row['ia${n}max']);
      }
    }
    if (row.containsKey('total')) add('Total', row['total'], row['maxtotal']);
    if (subject.marks.length == before)
      throw const FormatException('Missing IA scores');
  }
  return subjects.values.toList();
}
