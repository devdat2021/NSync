import 'package:flutter/material.dart';
import '../../../data/models/course_attendance.dart';
import '../../../core/constants/app_colors.dart';

class AttendanceSummaryCard extends StatelessWidget {
  final List<CourseData> courses;
  const AttendanceSummaryCard({super.key, required this.courses});

  @override
  Widget build(BuildContext context) {
    final totalAttended = courses.fold(0, (sum, c) => sum + c.attended);
    final totalConducted = courses.fold(0, (sum, c) => sum + c.total);
    final overallPct = totalConducted == 0
        ? 0.0
        : totalAttended / totalConducted * 100;
    final atRisk = courses.where((c) => c.isAtRisk).length;
    final inPenalty = courses.where((c) => c.isWarning).length;
    final progressFraction = (overallPct / 100).clamp(0.0, 1.0);
    final safe = courses.where((c) => c.isSafe).length;
    const lime = AppColors.accentGreenDark;
    const muted = Color(0xFFD0D0E9);
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OVERALL ATTENDANCE',
          style: TextStyle(
            color: muted,
            fontSize: 10.5,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            totalConducted == 0 ? '—' : '${overallPct.toStringAsFixed(1)}%',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 39,
              letterSpacing: -1.5,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '$totalAttended of $totalConducted classes attended',
          style: const TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF191B31), Color(0xFF292754), Color(0xFF383277)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: summary),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: 0, end: progressFraction),
                        builder: (_, v, __) => CircularProgressIndicator(
                          value: v,
                          strokeCap: StrokeCap.round,
                          strokeWidth: 7,
                          backgroundColor: Colors.white12,
                          color: lime,
                        ),
                      ),
                      const Center(
                        child: Icon(
                          Icons.event_available_outlined,
                          size: 31,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1, color: Colors.white12),
          const SizedBox(height: 13),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in [
                (lime, '$safe Safe'),
                (const Color(0xFFFFC45C), '$inPenalty Moderate'),
                (const Color(0xFFFF8098), '$atRisk At risk'),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: item.$1),
                    const SizedBox(width: 6),
                    Text(
                      item.$2,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
