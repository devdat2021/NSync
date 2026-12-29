import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/result_model.dart';

const _lime = AppColors.accentGreenDark;
const _caption = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.3,
);
const _motion = Duration(milliseconds: 220);

Color _secondary(AppColorSchemeExt c) => c.textPrimary.withValues(alpha: .68);

String _status(SemesterSummary s) => s.overallClass.trim().toLowerCase();
bool _passed(SemesterSummary s) =>
    const {'pass', 'passed'}.contains(_status(s));
bool _failed(SemesterSummary s) =>
    const {'fail', 'failed'}.contains(_status(s));

// The portal often repeats the programme before every semester title.
String _program(SemesterSummary s) {
  final parts = s.examName.split(' — ');
  return parts.length > 1 ? parts.first.trim() : s.degree.trim();
}

class ResultsView extends StatelessWidget {
  const ResultsView({
    super.key,
    required this.semesters,
    required this.expandedExamNo,
    required this.details,
    required this.onSelect,
    required this.onReload,
  });

  final List<SemesterSummary> semesters;
  final String? expandedExamNo;
  final Map<String, List<SubjectResult>> details;
  final ValueChanged<SemesterSummary> onSelect;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    if (semesters.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_outlined, size: 44, color: _secondary(c)),
              const SizedBox(height: 16),
              Text(
                'No results to display',
                style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onReload,
                icon: const Icon(Icons.refresh),
                label: const Text('Reload results'),
              ),
            ],
          ),
        ),
      );
    }
    final programs = semesters.map(_program).toSet();
    final program = programs.length == 1 ? programs.first : '';
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Overview(semesters: semesters, program: program),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 26, 2, 12),
              child: Text(
                'EXAM HISTORY',
                style: _caption.copyWith(color: _secondary(c)),
              ),
            ),
            for (final exam in semesters)
              _ExamCard(
                exam: exam,
                program: program,
                expanded: expandedExamNo == exam.examNo,
                subjects: details[exam.examNo],
                onTap: () => onSelect(exam),
              ),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.semesters, required this.program});
  final List<SemesterSummary> semesters;
  final String program;

  @override
  Widget build(BuildContext context) {
    final count = semesters.length;
    final passed = semesters.where(_passed).length;
    final known = semesters.every((s) => _passed(s) || _failed(s));
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.school_outlined, size: 18, color: _lime),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'ACADEMIC RECORD',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: _lime,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          program.isEmpty ? 'Semester results' : program,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 17,
            height: 1.28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$count ${count == 1 ? "exam" : "exams"} reported',
          style: const TextStyle(fontSize: 13, color: Color(0xFFC0C1D4)),
        ),
      ],
    );
    final ring = SizedBox.square(
      dimension: 96,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: passed / count),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => CircularProgressIndicator(
                value: value,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                color: _lime,
                backgroundColor: Colors.white12,
              ),
            ),
          ),
          Center(
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$passed/$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Passed',
                    style: TextStyle(
                      color: _lime,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF191B31), Color(0xFF292754), Color(0xFF383277)],
        ),
        border: Border.all(color: Colors.white12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: LayoutBuilder(
          builder: (_, constraints) {
            if (!known) return summary;
            if (constraints.maxWidth < 240 * scale) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  summary,
                  const SizedBox(height: 18),
                  Center(child: ring),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: summary),
                const SizedBox(width: 18),
                ring,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.exam,
    required this.program,
    required this.expanded,
    required this.subjects,
    required this.onTap,
  });
  final SemesterSummary exam;
  final String program;
  final bool expanded;
  final List<SubjectResult>? subjects;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? _lime : const Color(0xFF376700);
    final tint = _passed(exam)
        ? accent
        : _failed(exam)
        ? c.accentRed
        : _secondary(c);
    final title = program.isNotEmpty && exam.examName.startsWith('$program — ')
        ? exam.examName.substring(program.length + 3).trim()
        : exam.examName.trim();
    final date = exam.examDate.trim().split(RegExp(r'\s+'));
    final calendar =
        date.length == 2 &&
        RegExp(r'^[A-Za-z]{3,}$').hasMatch(date.first) &&
        RegExp(r'^\d{4}$').hasMatch(date.last);
    final muted = _secondary(c);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: c.surfaceBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: expanded ? accent.withValues(alpha: .52) : c.surfaceBorder,
          ),
        ),
        child: Column(
          children: [
            Semantics(
              button: true,
              expanded: expanded,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      if (calendar) ...[
                        Semantics(
                          label: exam.examDate,
                          excludeSemantics: true,
                          child: Container(
                            width: 52,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.pageBg,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: FittedBox(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    date.first.substring(0, 3).toUpperCase(),
                                    style: TextStyle(
                                      color: dark
                                          ? const Color(0xFFB3ACFF)
                                          : const Color(0xFF544BB7),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    date.last,
                                    style: TextStyle(
                                      color: c.textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title.isEmpty ? exam.examNo : title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            if (!calendar && exam.examDate.isNotEmpty)
                              Text(
                                exam.examDate,
                                style: TextStyle(color: muted, fontSize: 12),
                              ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 9,
                              runSpacing: 5,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (exam.overallClass.trim().isNotEmpty)
                                  Container(
                                    padding: AppDimens.pillPadding,
                                    decoration: BoxDecoration(
                                      color: tint.withValues(alpha: .11),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      exam.overallClass,
                                      style: AppTextStyles.pillLabel.copyWith(
                                        color: tint,
                                      ),
                                    ),
                                  ),
                                if (exam.resultDate.isNotEmpty)
                                  Text(
                                    'Published ${exam.resultDate}',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: expanded ? .5 : 0,
                        duration: _motion,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: expanded ? accent : muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: _motion,
              alignment: Alignment.topCenter,
              curve: Curves.easeOut,
              child: !expanded
                  ? const SizedBox(width: double.infinity)
                  : _Marks(subjects: subjects, accent: accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _Marks extends StatelessWidget {
  const _Marks({required this.subjects, required this.accent});
  final List<SubjectResult>? subjects;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final rows = subjects;
    final muted = _secondary(c);
    if (rows == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: LinearProgressIndicator(
          color: accent,
          semanticsLabel: 'Loading subject marks',
        ),
      );
    }
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No subject marks available',
          style: TextStyle(color: muted),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(color: c.divider, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              '${rows.length} ${rows.length == 1 ? "SUBJECT" : "SUBJECTS"}',
              style: _caption.copyWith(color: muted),
            ),
          ),
          for (final row in rows) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (row.subjectCode.isNotEmpty)
                        Text(
                          row.subjectCode,
                          style: AppTextStyles.courseCode.copyWith(
                            color: muted,
                          ),
                        ),
                      Text(
                        row.subjectName,
                        style: AppTextStyles.courseName.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 14,
                        runSpacing: 5,
                        children: [
                          Text(
                            'CIE  ${row.cieMarks ?? "—"}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          Text(
                            '${row.isPractical ? "Practical" : "SEE"}  ${row.seeMarks ?? "—"}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TOTAL',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      row.total?.toString() ?? '—',
                      style: AppTextStyles.statValue.copyWith(color: accent),
                    ),
                  ],
                ),
              ],
            ),
            if (row != rows.last)
              Divider(color: c.divider, height: 27)
            else
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
