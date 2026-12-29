import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/course_attendance.dart';
import 'attendance_card.dart';
import 'overall_stats.dart';
import 'resources_card.dart';

enum _Filter {
  all('All'),
  safe('Safe'),
  moderate('Moderate'),
  risk('At risk');

  const _Filter(this.label);
  final String label;

  bool matches(CourseData course) => switch (this) {
    all => true,
    safe => course.isSafe,
    moderate => course.isWarning,
    risk => course.isAtRisk,
  };
}

enum _Order {
  original('Default order'),
  low('Lowest attendance first'),
  high('Highest attendance first'),
  name('Course name');

  const _Order(this.label);
  final String label;
}

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.name,
    this.photoUrl,
    required this.courses,
    required this.loading,
    required this.updated,
    required this.onProfile,
    required this.onResources,
    required this.onRefresh,
  });
  final String name;
  final String? photoUrl;
  final String updated;
  final bool loading;
  final List<CourseData> courses;
  final VoidCallback onProfile;
  final VoidCallback onResources;
  final Future<void> Function() onRefresh;
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  _Filter filter = _Filter.all;
  _Order order = _Order.original;
  final refreshKey = GlobalKey<RefreshIndicatorState>();

  List<CourseData> get visible {
    final result = widget.courses.where(filter.matches).toList();
    switch (order) {
      case _Order.original:
        break;
      case _Order.low:
        result.sort((a, b) => a.percentage.compareTo(b.percentage));
      case _Order.high:
        result.sort((a, b) => b.percentage.compareTo(a.percentage));
      case _Order.name:
        result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final muted = c.textPrimary.withValues(alpha: .68);
    final now = DateTime.now();
    final names = widget.name.trim().split(RegExp(r'\s+'));
    final first = names.first;
    final hasName = first.isNotEmpty && first != 'XXX';
    final photo = Uri.tryParse(widget.photoUrl ?? '');
    final hasPhoto = photo != null &&
        (photo.scheme == 'https' || photo.scheme == 'http') &&
        photo.host.isNotEmpty;
    final personal = hasName
        ? first.characters.first.toUpperCase() +
              first.substring(first.characters.first.length).toLowerCase()
        : '';
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final courses = visible;
    final risk = widget.courses.where((course) => course.isAtRisk).length;
    final moderate = widget.courses.where((course) => course.isWarning).length;
    final insight = risk > 0
        ? '$risk ${risk == 1 ? "course needs" : "courses need"} attention'
        : moderate > 0
        ? '$moderate ${moderate == 1 ? "course" : "courses"} below 85%'
        : 'All courses at 85% or higher';

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: AttendanceView(
            refreshKey: refreshKey,
            courses: courses,
            onRefresh: widget.onRefresh,
            topChildren: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, d MMMM').format(now),
                            style: TextStyle(color: muted, fontSize: 13),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            hasName ? '$greeting, $personal' : greeting,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.55,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton(
                      tooltip: 'Open profile',
                      onPressed: widget.onProfile,
                      padding: EdgeInsets.zero,
                      icon: CircleAvatar(
                        radius: 22,
                        foregroundImage: hasPhoto
                            ? CachedNetworkImageProvider(photo.toString())
                            : null,
                        onForegroundImageError: hasPhoto ? (_, __) {} : null,
                        backgroundColor: const Color(0xFF33305F),
                        child: hasName
                            ? Text(
                                names
                                    .take(2)
                                    .map(
                                      (s) => s.characters.first.toUpperCase(),
                                    )
                                    .join(),
                                style: const TextStyle(
                                  color: Color(0xFFE5E1FF),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : const Icon(
                                Icons.person_outline,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.loading)
                Padding(
                  padding: const EdgeInsets.all(36),
                  child: Center(
                    child: CircularProgressIndicator(color: c.accentGreen),
                  ),
                )
              else if (widget.courses.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AttendanceSummaryCard(courses: widget.courses),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: HomeShortcuts(onResources: widget.onResources),
              ),
              if (!widget.loading) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your courses',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                                letterSpacing: -.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.updated,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh attendance',
                        onPressed: () => refreshKey.currentState?.show(),
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: muted,
                          size: 21,
                        ),
                      ),
                      PopupMenuButton<_Order>(
                        tooltip: 'Sort courses',
                        initialValue: order,
                        icon: Icon(
                          Icons.sort_rounded,
                          color: order == _Order.original
                              ? muted
                              : c.textPrimary,
                        ),
                        onSelected: (value) => setState(() => order = value),
                        itemBuilder: (_) => [
                          for (final option in _Order.values)
                            CheckedPopupMenuItem(
                              value: option,
                              checked: option == order,
                              child: Text(option.label),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (widget.courses.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          for (final option in _Filter.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                label: Text(option.label),
                                showCheckmark: false,
                                selected: filter == option,
                                shape: const StadiumBorder(),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: c.surfaceBg,
                                selectedColor: AppColors.accentGreenDark,
                                side: BorderSide(
                                  color: filter == option
                                      ? Colors.transparent
                                      : c.surfaceBorder,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: filter == option
                                      ? AppColors.darkPageBg
                                      : muted,
                                ),
                                onSelected: (_) =>
                                    setState(() => filter = option),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (filter == _Filter.all)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(17, 0, 16, 4),
                      child: Text(
                        insight,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                ],
                if (courses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Center(
                      child: Text(
                        widget.courses.isEmpty
                            ? 'No courses available'
                            : 'No courses in this category',
                        style: TextStyle(color: muted),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
