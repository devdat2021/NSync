import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/resources.dart';
import '../../data/repositories/notes.dart';
import 'pdf_viewer_screen.dart';

class ResourcesView extends StatefulWidget {
  final List<String> courseNames;
  final Future<List<ResourceData>> Function(List<String>) loadResources;
  const ResourcesView({
    super.key,
    required this.courseNames,
    this.loadResources = ResourceService.fetchForAllCourses,
  });

  @override
  State<ResourcesView> createState() => _ResourcesViewState();
}

class _ResourcesViewState extends State<ResourcesView> {
  List<ResourceData> _resources = [];
  bool _loading = true;
  bool _failed = false;
  String? _openingId;
  final _search = TextEditingController();
  String? _course;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await widget
          .loadResources(widget.courseNames)
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      setState(() {
        _resources = items;
        _failed = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _open(ResourceData r) async {
    if (_openingId != null) return;
    setState(() => _openingId = r.id);
    String? url;
    try {
      url = await ResourceService.getSignedUrl(
        r.filePath,
      ).timeout(const Duration(seconds: 30));
    } catch (_) {
      url = null;
    }
    if (!mounted) return;
    setState(() => _openingId = null);
    final fileUrl = url;
    if (fileUrl == null || fileUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open file. Please try again.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(url: fileUrl, title: r.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final muted = c.textPrimary.withValues(alpha: .68);
    final codes =
        _resources
            .map((r) => r.courseCode.trim())
            .where((code) => code.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final query = _search.text.trim().toLowerCase();
    final filtered = _resources
        .where(
          (item) =>
              (_course == null || item.courseCode.trim() == _course) &&
              (item.title.toLowerCase().contains(query) ||
                  item.courseCode.toLowerCase().contains(query)),
        )
        .toList();

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Resources',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: c.accentGreen,
                      semanticsLabel: 'Loading resources',
                    ),
                  )
                : CustomScrollView(
                    key: const PageStorageKey('resources'),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        sliver: SliverToBoxAdapter(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF191B31), Color(0xFF383277)],
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'COURSE LIBRARY',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accentGreenDark,
                                          fontSize: 11,
                                          letterSpacing: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 9),
                                      const Text(
                                        'Notes & past papers',
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      if (_resources.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          '${_resources.length} ${_resources.length == 1 ? "document" : "documents"}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.auto_stories_outlined,
                                  color: Color(0xFFCBC6FF),
                                  size: 42,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_resources.isNotEmpty) ...[
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(
                            child: TextField(
                              controller: _search,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: c.surfaceBg,
                                hintText: 'Search by title or course code',
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: muted,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: muted,
                                ),
                                suffixIcon: _search.text.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () =>
                                            setState(_search.clear),
                                      ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: c.surfaceBorder,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: c.accentGreen),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (codes.length > 1)
                          SliverToBoxAdapter(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final code in <String?>[null, ...codes])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: Text(code ?? 'All'),
                                        selected: code == _course,
                                        showCheckmark: false,
                                        onSelected: (_) =>
                                            setState(() => _course = code),
                                        shape: const StadiumBorder(),
                                        backgroundColor: c.surfaceBg,
                                        selectedColor:
                                            AppColors.accentGreenDark,
                                        side: BorderSide(
                                          color: c.surfaceBorder,
                                        ),
                                        labelStyle: TextStyle(
                                          color: code == _course
                                              ? AppColors.darkPageBg
                                              : c.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                      if (filtered.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _resources.isEmpty
                                        ? Icons.folder_open_rounded
                                        : Icons.search_off_rounded,
                                    size: 46,
                                    color: muted,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    _resources.isEmpty
                                        ? 'No resources found'
                                        : 'No matching resources',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.appBarTitle.copyWith(
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    _failed
                                        ? 'The library is unavailable right now.'
                                        : _resources.isEmpty
                                        ? 'There are no files for your courses yet.'
                                        : 'Try another title or course code.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          AppColors.accentGreenDark,
                                      foregroundColor: AppColors.darkPageBg,
                                    ),
                                    onPressed: () {
                                      if (_resources.isNotEmpty) {
                                        setState(() {
                                          _search.clear();
                                          _course = null;
                                        });
                                      } else if (!_loading) {
                                        setState(() => _loading = true);
                                        _load();
                                      }
                                    },
                                    icon: Icon(
                                      _resources.isEmpty
                                          ? Icons.refresh_rounded
                                          : Icons.clear_all_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      _resources.isEmpty
                                          ? 'Retry'
                                          : 'Clear filters',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: AppDimens.listPadding,
                          sliver: SliverList.builder(
                            itemCount: filtered.length,
                            itemBuilder: (_, index) {
                              final file = filtered[index];
                              return Padding(
                                padding: AppDimens.tileMargin,
                                child: Material(
                                  color: c.surfaceBg,
                                  clipBehavior: Clip.antiAlias,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(color: c.surfaceBorder),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 5,
                                    ),
                                    onTap: _openingId == null
                                        ? () => _open(file)
                                        : null,
                                    leading: Container(
                                      width: 38,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: c.accentRed.withValues(
                                          alpha: .10,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.picture_as_pdf_outlined,
                                        color: c.accentRed,
                                        size: 20,
                                      ),
                                    ),
                                    title: Text(
                                      file.title.isEmpty
                                          ? 'Untitled document'
                                          : file.title,
                                      style: AppTextStyles.courseName.copyWith(
                                        color: c.textPrimary,
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      file.courseCode.isEmpty
                                          ? 'PDF'
                                          : '${file.courseCode}  ·  PDF',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: _openingId == file.id
                                        ? SizedBox.square(
                                            dimension: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: c.accentGreen,
                                            ),
                                          )
                                        : Icon(
                                            Icons.chevron_right_rounded,
                                            color: muted,
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
