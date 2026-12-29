import 'package:flutter/material.dart';
import '../../../core/constants/threshold.dart';
import '../../../data/models/course_attendance.dart';
import '../../../core/constants/app_colors.dart';
import '../course_detail.dart';
import '../../../utils/analytics.dart';

class AttendanceView extends StatelessWidget {
  final GlobalKey<RefreshIndicatorState>? refreshKey;
  final List<CourseData> courses;
  final List<Widget> topChildren;
  final Future<void> Function() onRefresh;

  const AttendanceView({
    super.key,
    required this.courses,
    required this.onRefresh,
    this.topChildren = const [],
    this.refreshKey,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final tiles = SliverChildBuilderDelegate(
      (context, index) => CourseTile(
        course: courses[index],
        onTap: () {
          AnalyticsService.logCourseDetailView(courses[index].code);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailScreen(course: courses[index]),
            ),
          );
        },
      ),
      childCount: courses.length,
    );
    return RefreshIndicator(
      key: refreshKey,
      onRefresh: onRefresh,
      color: c.accentGreen,
      backgroundColor: c.surfaceBg,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          for (final child in topChildren) SliverToBoxAdapter(child: child),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              topChildren.isEmpty ? 16 : 8,
              16,
              32,
            ),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                if (constraints.crossAxisExtent < 830 ||
                    MediaQuery.textScalerOf(context).scale(16) > 18) {
                  return SliverList(delegate: tiles);
                }
                return SliverGrid(
                  delegate: tiles,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 184,
                    crossAxisSpacing: 16,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Course tile ──────────────────────────────────────────────────────────────

class CourseTile extends StatelessWidget {
  final CourseData course;
  final VoidCallback? onTap;

  const CourseTile({super.key, required this.course, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);

    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = c.textPrimary.withValues(alpha: .68);
    final status = course.isSafe
        ? (dark ? c.accentGreen : const Color(0xFF396900))
        : course.isWarning
        ? (dark ? const Color(0xFFFFC45C) : const Color(0xFF965600))
        : c.accentRed;
    final action = course.isSafe
        ? 'Can skip ${course.bunkable}'
        : 'Attend ${course.mustAttend} for 85%';
    return Padding(
      padding: AppDimens.tileMargin,
      child: Material(
        color: c.surfaceBg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.surfaceBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: course.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.name,
                            style: AppTextStyles.courseName.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            course.code,
                            style: AppTextStyles.courseCode.copyWith(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${course.percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: status,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: muted, size: 18),
                  ],
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (_, size) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          minHeight: 6,
                          value: (course.percentage / 100).clamp(0.0, 1.0),
                          color: status,
                          backgroundColor: c.divider,
                        ),
                      ),
                      for (final threshold in [
                        AttendanceThresholds.warning,
                        AttendanceThresholds.safe,
                      ])
                        Positioned(
                          left: size.maxWidth * threshold / 100 - 1,
                          child: Container(
                            width: 2,
                            height: 6,
                            color: c.surfaceBg,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${course.attended}/${course.total} classes',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    Text(
                      action,
                      style: TextStyle(
                        color: status,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
