import 'package:url_launcher/url_launcher.dart';
import 'settings.dart';
import 'terms_and_conditions.dart';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../data/repositories/attendance_data.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await LocalCache.getProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.pageBg,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Profile',
          style: AppTextStyles.appBarTitle.copyWith(color: c.textPrimary),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: c.accentGreen))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ProfileBody(
                  profile: _profile ?? const {},
                  onLogout: widget.onLogout,
                ),
              ),
            ),
    );
  }
}

class ProfileBody extends StatelessWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onLogout;
  const ProfileBody({super.key, required this.profile, required this.onLogout});

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out of NSync?'),
        content: const Text(
          'Your saved sign-in details and cached data will be cleared from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: onLogout, child: const Text('Log out')),
        ],
      ),
    );
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'NSync',
      applicationVersion: '2.0.0',
      children: [
        const SizedBox(height: 16),
        const Text('Creators', style: AppTextStyles.courseName),
        for (final link in [
          ('P Devdat', 'https://github.com/devdat2021'),
          ('Pramukh A Nayak', 'https://github.com/pramukhnayak7'),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(link.$1),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => launchUrl(Uri.parse(link.$2)),
          ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.code_rounded),
          title: const Text('Source code'),
          onTap: () =>
              launchUrl(Uri.parse('https://github.com/devdat2021/NSync')),
        ),
      ],
    );
  }

  String _get(String key, [String fallback = '—']) =>
      profile[key]?.toString().isNotEmpty == true
      ? profile[key].toString()
      : fallback;

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // ── Avatar + name hero ─────────────────────────────────────────
        if (profile.isNotEmpty) ...[
          _AvatarHero(
            photoUrl: _get('photopath'),
            name: _get('fname'),
            usn: _get('strRegno'),
            degree: _get('degree'),
            c: c,
          ),

          const SizedBox(height: 24),

          _SectionHeader(label: 'Account', c: c),
          const SizedBox(height: 8),
          _InfoCard(
            title: 'Personal information',
            icon: Icons.person_outline_rounded,
            rows: [
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Full name',
                value: _get('fname'),
              ),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Father',
                value: _get('ffatname'),
              ),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Mother',
                value: _get('fmotname'),
              ),
              _InfoRow(
                icon: Icons.category_outlined,
                label: 'Category',
                value: _get('category'),
              ),
            ],
          ),

          const SizedBox(height: 8),
          _InfoCard(
            title: 'Academic information',
            icon: Icons.school_outlined,
            rows: [
              _InfoRow(
                icon: Icons.school_outlined,
                label: 'College',
                value: _get('college'),
              ),
              _InfoRow(
                icon: Icons.numbers_rounded,
                label: 'USN',
                value: _get('strRegno'),
              ),
              _InfoRow(
                icon: Icons.book_outlined,
                label: 'Programme',
                value: _get('degree'),
              ),
              _InfoRow(
                icon: Icons.tag_rounded,
                label: 'Degree code',
                value: _get('fdegree'),
              ),
              _InfoRow(
                icon: Icons.account_balance_outlined,
                label: 'Fee type',
                value: _get('feetype'),
              ),
            ],
          ),

          const SizedBox(height: 8),
          _InfoCard(
            title: 'Contact information',
            icon: Icons.alternate_email_rounded,
            rows: [
              _InfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: _get('strEmail'),
              ),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'Mobile',
                value: _get('strMobile'),
              ),
              _InfoRow(
                icon: Icons.phone_callback_outlined,
                label: 'Parent mobile',
                value: _get('strParentMob'),
              ),
            ],
          ),
        ] else
          const Text('Could not load profile.'),
        const SizedBox(height: 24),
        _SectionHeader(label: 'Preferences & support', c: c),
        const SizedBox(height: 8),
        Material(
          color: c.surfaceBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: c.surfaceBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final item in <(IconData, String, VoidCallback)>[
                (
                  Icons.tune_rounded,
                  'Settings & appearance',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                (Icons.info_outline, 'About NSync', () => _about(context)),
                (
                  Icons.description_outlined,
                  'Terms & conditions',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsAndConditionsPage(),
                    ),
                  ),
                ),
                (
                  Icons.feedback_outlined,
                  'Help & feedback',
                  () => launchUrl(
                    Uri.parse('https://forms.gle/3HFozoqR4GytyTVU8'),
                  ),
                ),
              ])
                ListTile(
                  leading: Icon(
                    item.$1,
                    color: c.textPrimary.withValues(alpha: .68),
                    size: 20,
                  ),
                  title: Text(
                    item.$2,
                    style: AppTextStyles.courseName.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: c.textMuted,
                  ),
                  onTap: item.$3,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => _confirmLogout(context),
          style: TextButton.styleFrom(foregroundColor: c.accentRed),
          icon: const Icon(Icons.logout_rounded, size: 19),
          label: const Text('Log out'),
        ),
      ],
    );
  }
}

// ─── Avatar hero ──────────────────────────────────────────────────────────────

class _AvatarHero extends StatelessWidget {
  final String photoUrl;
  final String name;
  final String usn;
  final String degree;
  final AppColorSchemeExt c;

  const _AvatarHero({
    required this.photoUrl,
    required this.name,
    required this.usn,
    required this.degree,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final fallback = Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFFE5E1FF),
          fontWeight: FontWeight.w700,
          fontSize: 22,
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF191B31), Color(0xFF383277)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.surfaceBorder),
      ),
      child: Row(
        children: [
          // Photo
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: AppColors.accentGreenDark.withValues(alpha: .4),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusMd - 2),
              child: photoUrl == '—'
                  ? fallback
                  : CachedNetworkImage(
                      imageUrl: photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => fallback,
                      errorWidget: (_, __, ___) => fallback,
                    ),
            ),
          ),

          const SizedBox(width: 16),

          // Name + USN
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.courseName.copyWith(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                // USN pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreenDark.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    border: Border.all(
                      color: AppColors.accentGreenDark.withValues(alpha: .25),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    usn,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentGreenDark,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  degree,
                  style: AppTextStyles.statLabel.copyWith(
                    color: Colors.white70,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_InfoRow> rows;
  const _InfoCard({
    required this.rows,
    required this.icon,
    required this.title,
  });
  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: c.surfaceBorder),
    );
    return Material(
      color: c.surfaceBg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey(title),
        shape: shape,
        collapsedShape: shape,
        title: Text(
          title,
          style: AppTextStyles.courseName.copyWith(color: c.textPrimary),
        ),
        leading: Icon(
          icon,
          size: 20,
          color: c.textPrimary.withValues(alpha: .68),
        ),
        iconColor: c.accentGreen,
        collapsedIconColor: c.textMuted,
        children: [
          for (final row in rows) ...[
            Divider(height: 1, color: c.divider),
            row,
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColorSchemeExt.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.textMuted),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.statLabel.copyWith(color: c.textMuted),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.courseName.copyWith(
                color: c.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  final AppColorSchemeExt c;

  const _SectionHeader({required this.label, required this.c});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: c.textPrimary.withValues(alpha: .68),
        ),
      ),
    );
  }
}
