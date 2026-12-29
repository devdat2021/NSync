import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';

enum AppTab {
  home('Home', Icons.home_outlined, Icons.home_rounded),
  resources('Resources', Icons.menu_book_outlined, Icons.menu_book_rounded),
  results(
    'Results',
    Icons.insert_chart_outlined_rounded,
    Icons.insert_chart_rounded,
  ),
  profile('Profile', Icons.person_outline_rounded, Icons.person_rounded);

  const AppTab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class TabBarDock extends StatelessWidget {
  const TabBarDock({super.key, required this.current, required this.onSelect});
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Material(
            elevation: 3,
            shadowColor: Colors.black26,
            color: dark ? const Color(0xFF1C1C2C) : c.surfaceBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(34),
              side: BorderSide(color: c.surfaceBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                for (final tab in AppTab.values)
                  Expanded(
                    child: Semantics(
                      selected: current == tab,
                      button: true,
                      child: InkWell(
                        onTap: () => onSelect(tab),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 48,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: current == tab
                                      ? AppColors.accentGreenDark
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  current == tab ? tab.selectedIcon : tab.icon,
                                  size: 21,
                                  color: current == tab
                                      ? AppColors.darkPageBg
                                      : c.textPrimary.withValues(alpha: .68),
                                ),
                              ),
                              const SizedBox(height: 3),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tab.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: current == tab
                                        ? c.textPrimary
                                        : c.textPrimary.withValues(alpha: .68),
                                    fontWeight: current == tab
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

// Mount each page on first selection, then retain its scroll and expansion state.
class AppTabs extends StatefulWidget {
  const AppTabs({super.key, required this.pageBuilder});
  final Widget Function(AppTab tab, ValueChanged<AppTab> select) pageBuilder;
  @override
  State<AppTabs> createState() => _AppTabsState();
}

class _AppTabsState extends State<AppTabs> {
  AppTab current = AppTab.home;
  final visited = {AppTab.home};

  void select(AppTab tab) {
    if (current == tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      current = tab;
      visited.add(tab);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: current == AppTab.home,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) select(AppTab.home);
      },
      child: Scaffold(
        backgroundColor: AppColorSchemeExt.of(context).pageBg,
        resizeToAvoidBottomInset: false,
        body: IndexedStack(
          index: current.index,
          children: [
            for (final tab in AppTab.values)
              TickerMode(
                enabled: current == tab,
                child: visited.contains(tab)
                    ? PrimaryScrollController.none(
                        child: widget.pageBuilder(tab, select),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
        bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : TabBarDock(current: current, onSelect: select),
      ),
    );
  }
}
