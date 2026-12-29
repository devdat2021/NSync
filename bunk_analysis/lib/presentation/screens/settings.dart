import 'package:flutter/material.dart';
import '../../main.dart' show themeModeNotifier;
import '../../core/constants/app_colors.dart';
import '../../utils/analytics.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final muted = c.textPrimary.withValues(alpha: .68);
    final section = TextStyle(
      color: muted,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.3,
    );
    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.textPrimary,
        title: Text(
          'Settings',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Text('APPEARANCE', style: section),
                const SizedBox(height: 12),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeModeNotifier,
                  builder: (_, mode, __) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final option in [
                        ThemeMode.light,
                        ThemeMode.dark,
                      ]) ...[
                        if (option == ThemeMode.dark) const SizedBox(width: 12),
                        Expanded(
                          child: _ThemeChoice(
                            dark: option == ThemeMode.dark,
                            selected: mode == option,
                            onTap: () {
                              if (mode == option) return;
                              themeModeNotifier.value = option;
                              AnalyticsService.logThemeToggle(option.name);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text('ACCOUNT & APP', style: section),
                const SizedBox(height: 12),
                Material(
                  color: c.surfaceBg,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: c.surfaceBorder),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        leading: Icon(Icons.shield_outlined, color: muted),
                        title: Text(
                          'Security',
                          style: AppTextStyles.courseName.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          'How sign-in details are stored',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: muted,
                        ),
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (dialog) => AlertDialog(
                            backgroundColor: c.surfaceBg,
                            title: const Text('Security'),
                            content: const Text(
                              'NSync saves your sign-in details on this device. Logging out clears these details and your cached data.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialog),
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(height: 1, indent: 56, color: c.divider),
                      ListTile(
                        leading: Icon(Icons.info_outline_rounded, color: muted),
                        title: Text(
                          'App version',
                          style: AppTextStyles.courseName.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                        trailing: Text(
                          '2.0.0',
                          style: TextStyle(
                            color: muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.dark,
    required this.selected,
    required this.onTap,
  });
  final bool dark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final accent = Theme.of(context).brightness == Brightness.dark
        ? c.accentGreen
        : const Color(0xFF396900);
    final ink = dark ? Colors.white : AppColors.lightTextPrimary;
    final label = dark ? 'Dark' : 'Light';
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: c.surfaceBg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? accent : c.surfaceBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: dark ? AppColors.darkPageBg : AppColors.lightPageBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            dark
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            color: ink,
                            size: 16,
                          ),
                          const Spacer(),
                          CircleAvatar(
                            radius: 6,
                            backgroundColor: ink.withValues(alpha: .2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Container(
                        height: 43,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF191B31), Color(0xFF383277)],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: FittedBox(
                                alignment: Alignment.centerLeft,
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'NSync',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 2,
                                  color: AppColors.accentGreenDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final color in AppColors.courseColors.take(2))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(Icons.circle, size: 6, color: color),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 4,
                                  color: ink.withValues(alpha: .2),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Container(
                                width: 12,
                                height: 4,
                                color: dark
                                    ? AppColors.accentGreenDark
                                    : AppColors.accentGreen,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: AppTextStyles.courseName.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: selected ? accent : c.textMuted,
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
