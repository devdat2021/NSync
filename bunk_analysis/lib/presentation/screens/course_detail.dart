// lib/presentation/screens/course_detail_screen.dart

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/course_attendance.dart';
import '../../core/constants/threshold.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseData course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late int _simAttended;
  late int _simTotal;

  @override
  void initState() {
    super.initState();
    _simAttended = widget.course.attended;
    _simTotal = widget.course.total;
  }

  double get _simPct => _simTotal == 0 ? 0 : (_simAttended / _simTotal) * 100;
  // bool get _simSafe => _simPct >= 75;
  bool get _simSafe => _simPct >= AttendanceThresholds.safe;
  bool get _simWarning =>
      _simPct >= AttendanceThresholds.warning &&
      _simPct < AttendanceThresholds.safe;
  bool get _simAtRisk => _simPct < AttendanceThresholds.warning;
  bool get _isDirty =>
      _simAttended != widget.course.attended ||
      _simTotal != widget.course.total;

  void _reset() => setState(() {
    _simAttended = widget.course.attended;
    _simTotal = widget.course.total;
  });

  // Attend n future classes
  void _attendMore(int n) => setState(() {
    _simAttended += n;
    _simTotal += n;
  });
  int get _bunkable {
    final max = (_simAttended / 0.85).floor() - _simTotal;
    return max < 0 ? 0 : max;
  }

  int get _mustAttend {
    final needed = ((0.85 * _simTotal) - _simAttended) / 0.15;
    return needed.ceil().clamp(0, 999);
  }

  int get _classesToClearPenalty {
    if (!_simWarning) return 0;
    final needed = ((0.85 * _simTotal) - _simAttended) / 0.15;
    return needed.ceil().clamp(0, 999);
  }

  // Bunk n future classes
  void _bunkMore(int n) => setState(() {
    _simTotal += n;
  });

  // int get _bunkable {
  //   final max = (_simAttended / 0.75).floor() - _simTotal;
  //   return max < 0 ? 0 : max;
  // }

  // int get _mustAttend {
  //   final needed = ((0.75 * _simTotal) - _simAttended) / 0.25;
  //   return needed.ceil().clamp(0, 999);
  // }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final course = widget.course;

    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? c.accentGreen : const Color(0xFF396900);
    final amber = dark ? const Color(0xFFFFC45C) : const Color(0xFF945400);
    final status = _simSafe
        ? green
        : _simWarning
        ? amber
        : c.accentRed;
    final muted = c.textPrimary.withValues(alpha: .68);

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Attendance simulator',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: _isDirty ? _reset : null,
            style: TextButton.styleFrom(
              foregroundColor: green,
              disabledForegroundColor: c.textMuted,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: course.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        course.code,
                        style: AppTextStyles.courseCode.copyWith(color: muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  course.name,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.35,
                  ),
                ),
                const SizedBox(height: 16),
                _StatCard(
                  course: course,
                  simAttended: _simAttended,
                  simTotal: _simTotal,
                  simPct: _simPct,
                  isDirty: _isDirty,
                  accent: _simSafe
                      ? AppColors.accentGreenDark
                      : _simAtRisk
                      ? const Color(0xFFFF859C)
                      : const Color(0xFFFFC45C),
                ),
                const SizedBox(height: 12),
                _Guidance(
                  color: status,
                  safe: _simSafe,
                  warning: _simWarning,
                  bunkable: _bunkable,
                  mustAttend: _mustAttend,
                  classesToClearPenalty: _classesToClearPenalty,
                ),
                const SizedBox(height: 24),
                Text(
                  'Future classes',
                  style: AppTextStyles.appBarTitle.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'These changes only affect the simulation.',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                _SimCard(
                  label: 'Attend',
                  icon: Icons.check_circle_outline_rounded,
                  color: green,
                  steps: const [5, 10, 20],
                  onQuick: _attendMore,
                  onAdd: () => _attendMore(1),
                  onSubtract: () {
                    if (_simAttended > widget.course.attended &&
                        _simTotal > widget.course.total) {
                      _attendMore(-1);
                    }
                  },
                  count: _simAttended - widget.course.attended,
                ),
                const SizedBox(height: 12),
                _SimCard(
                  label: 'Skip',
                  icon: Icons.remove_circle_outline_rounded,
                  color: c.accentRed,
                  steps: const [2, 5, 10, 20],
                  onQuick: _bunkMore,
                  onAdd: () => _bunkMore(1),
                  onSubtract: () {
                    if (_simTotal - _simAttended >
                        widget.course.total - widget.course.attended) {
                      _bunkMore(-1);
                    }
                  },
                  count:
                      (_simTotal - _simAttended) -
                      (widget.course.total - widget.course.attended),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final CourseData course;
  final int simAttended;
  final int simTotal;
  final double simPct;
  final Color accent;
  final bool isDirty;
  const _StatCard({
    required this.course,
    required this.simAttended,
    required this.simTotal,
    required this.simPct,
    required this.isDirty,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final origPct = course.total == 0
        ? 0.0
        : course.attended / course.total * 100;
    const secondary = Color(0xFFD6D5ED);
    const caption = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      color: secondary,
    );
    final delta = (simPct - origPct).abs().toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF191B31), Color(0xFF292754), Color(0xFF383277)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CURRENT', style: caption),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${origPct.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 22,
                  color: Colors.white54,
                ),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('PROJECTED', style: caption),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${simPct.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: accent,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                '$simAttended attended · ${simTotal - simAttended} missed · $simTotal total',
                style: const TextStyle(color: secondary, fontSize: 12),
              ),
              if (isDirty)
                Text(
                  '${delta == "0.0"
                      ? ""
                      : simPct >= origPct
                      ? "+"
                      : "−"}$delta pts',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (_, box) => Stack(
              clipBehavior: Clip.none,
              children: [
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  tween: Tween(end: (simPct / 100).clamp(0.0, 1.0)),
                  builder: (_, value, __) => LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    color: accent,
                    backgroundColor: Colors.white24,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                for (final threshold in [
                  AttendanceThresholds.warning,
                  AttendanceThresholds.safe,
                ])
                  Positioned(
                    left: box.maxWidth * threshold / 100 - 1,
                    top: -3,
                    child: Container(
                      width: 2,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black38, width: .5),
                      ),
                    ),
                  ),
                if (isDirty)
                  Positioned(
                    left: box.maxWidth * (origPct / 100).clamp(0.0, 1.0) - 5,
                    top: -1,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF292754),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '75% minimum',
                style: TextStyle(fontSize: 12, color: secondary),
              ),
              Text(
                '85% safe',
                style: TextStyle(fontSize: 12, color: secondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Guidance extends StatelessWidget {
  final bool safe;
  final bool warning;
  final int bunkable;
  final int mustAttend;
  final int classesToClearPenalty;
  final Color color;
  const _Guidance({
    required this.safe,
    required this.warning,
    required this.bunkable,
    required this.mustAttend,
    required this.classesToClearPenalty,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final count = safe
        ? bunkable
        : warning
        ? classesToClearPenalty
        : mustAttend;
    final classes = count == 1 ? 'class' : 'classes';
    final message = safe
        ? count == 0
              ? 'Skipping one class would put you below 85%.'
              : 'You can skip $count $classes and stay at or above 85%.'
        : count == 0
        ? 'No classes recorded yet.'
        : 'Attend the next $count $classes to reach 85%.';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .22)),
      ),
      child: Row(
        children: [
          Icon(
            safe
                ? Icons.check_circle_outline_rounded
                : warning
                ? Icons.info_outline_rounded
                : Icons.warning_amber_rounded,
            color: color,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  safe
                      ? 'Safe'
                      : warning
                      ? 'Moderate · Penalty zone'
                      : count == 0
                      ? 'No attendance yet'
                      : 'At risk · Below 75%',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: TextStyle(
                    color: c.textPrimary.withValues(alpha: .82),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimCard extends StatelessWidget {
  const _SimCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.steps,
    required this.onQuick,
    required this.count,
    required this.onAdd,
    required this.onSubtract,
  });
  final String label;
  final IconData icon;
  final Color color;
  final List<int> steps;
  final ValueChanged<int> onQuick;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onSubtract;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 21),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: c.textPrimary,
          ),
        ),
      ],
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: '$label one fewer',
          onPressed: count > 0 ? onSubtract : null,
          style: IconButton.styleFrom(
            backgroundColor: c.divider,
            foregroundColor: c.textPrimary,
            disabledForegroundColor: c.textMuted,
          ),
          icon: const Icon(Icons.remove_rounded, size: 21),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: AppTextStyles.statValue.copyWith(
              color: count > 0 ? color : c.textPrimary,
            ),
          ),
        ),
        IconButton(
          tooltip: '$label one more',
          onPressed: onAdd,
          style: IconButton.styleFrom(
            backgroundColor: color.withValues(alpha: .13),
            foregroundColor: color,
          ),
          icon: const Icon(Icons.add_rounded, size: 21),
        ),
      ],
    );
    return Material(
      color: c.surfaceBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [heading, controls],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (final n in steps) ...[
                  if (n != steps.first) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      label: '$label $n classes',
                      excludeSemantics: true,
                      button: true,
                      onTap: () => onQuick(n),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: color.withValues(alpha: .08),
                          foregroundColor: color,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => onQuick(n),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '+$n',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
