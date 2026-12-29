import 'package:bunk_analysis/data/repositories/result_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads getResults rows and honours the published total', () {
    final subjects = parseSemesterResults({
      'body': [
        {
          'subject': 'CS101-1 - Algorithms - Part I',
          'mthprue': 'Th.',
          'ia_exam': ' 32 ',
          'uni_exam': '40',
          'thtot': '73',
        },
        {
          'subject': 'CS101-1 - Algorithms Lab',
          'mthprue': 'Pr.',
          'ia_exam': 35,
          'uni_exam': '-',
          'viva_exam': '20',
          'thtot': 55,
        },
      ],
    });
    expect(subjects.first.subjectCode, 'CS101-1');
    expect(subjects.first.subjectName, 'Algorithms - Part I');
    expect(subjects.first.isPractical, isFalse);
    expect(subjects.first.cieMarks, 32);
    expect(subjects.first.seeMarks, 40);
    expect(subjects.first.total, 73);
    expect(subjects.last.isPractical, isTrue);
    expect(subjects.last.seeMarks, 20);
    expect(subjects.last.total, 55);
  });

  test('missing marks are distinct from zero', () {
    final rows = parseSemesterResults({
      'body': [
        {'subject': 'Project', 'thtot': '-', 'uni_exam': '-'},
        {'subject': 'Seminar', 'thtot': '0'},
      ],
    });
    expect(rows.first.total, isNull);
    expect(rows.last.total, 0);
  });

  test('accepts legacy results and rejects missing result payloads', () {
    final legacy = parseSemesterResults({
      'data': {
        'Math [MA101]': {
          '1': {'s': 'SEE', 'm': '40'},
          '2': {'s': 'CIE', 'm': '30'},
        },
      },
    });
    expect(legacy.single.total, 70);
    expect(() => parseSemesterResults({}), throwsFormatException);
  });
}
