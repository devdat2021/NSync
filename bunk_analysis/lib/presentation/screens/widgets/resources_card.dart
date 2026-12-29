import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../ia_marks.dart';

class HomeShortcuts extends StatelessWidget {
  const HomeShortcuts({super.key, required this.onResources});
  final VoidCallback onResources;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget shortcut(
      String label,
      IconData icon,
      Color color,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: Material(
          color: c.surfaceBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: c.surfaceBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: c.textMuted,
                    size: 11,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        shortcut(
          'IA Marks',
          Icons.fact_check_outlined,
          dark ? c.accentGreen : const Color(0xFF396900),
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IaMarksScreen()),
          ),
        ),
        const SizedBox(width: 10),
        shortcut(
          'PYQs & notes',
          Icons.auto_stories_outlined,
          dark ? const Color(0xFFB7AFFF) : const Color(0xFF5144B5),
          onResources,
        ),
      ],
    );
  }
}
