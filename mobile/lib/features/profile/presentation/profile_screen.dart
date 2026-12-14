import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/app_routes.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/preferences/preferences_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../schedules/presentation/schedules_provider.dart';

/// Caretendy Profile & Settings tab (`UX_FLOW.md` §8).
///
/// Includes account identity, System/Light/Dark theme preference, default
/// currency display (`IDR`), Design System QA shortcut, and confirmed Sign Out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final prefs = context.watch<PreferencesProvider>();
    final schedulesProvider = context.read<SchedulesProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Text(
          'Profile',
          style: AppTypography.title.copyWith(color: colors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            112,
          ),
          children: [
            // Account Identity Card
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: colors.surfaceWarm,
                borderRadius: AppRadius.card,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.border),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user?.initials ?? 'C',
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.warmAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Caretendy Member',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'Not signed in',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Appearance / Theme Preference
            const SectionHeader(title: 'Appearance'),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme preference',
                    style: AppTypography.cardTitle.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Match your phone or pick Light or Dark theme.',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'System',
                          icon: Icons.brightness_auto_outlined,
                          selected: themeProvider.isSystem,
                          onTap: () =>
                              themeProvider.setThemeMode(ThemeMode.system),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'Light',
                          icon: Icons.light_mode_outlined,
                          selected: themeProvider.isLight,
                          onTap: () =>
                              themeProvider.setThemeMode(ThemeMode.light),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _ThemeOptionButton(
                          label: 'Dark',
                          icon: Icons.dark_mode_outlined,
                          selected: themeProvider.isDark,
                          onTap: () =>
                              themeProvider.setThemeMode(ThemeMode.dark),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Preferences
            const SectionHeader(title: 'Preferences'),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  _SettingsRow(
                    key: const ValueKey<String>('profile-currency-row'),
                    icon: Icons.payments_outlined,
                    title: 'Default currency',
                    subtitle: 'Used across spending insights and logs',
                    trailingText: prefs.currencyCode,
                    onTap: () => _showCurrencyPicker(context, prefs),
                  ),
                  Divider(height: 1, color: colors.divider),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 20,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Care reminders',
                                style: AppTypography.body.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Notify 3 days, 1 day, and on due day (9:00 AM)',
                                style: AppTypography.caption.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          key: const ValueKey<String>(
                            'profile-reminders-switch',
                          ),
                          value: prefs.notificationsEnabled,
                          activeThumbColor: colors.warmAccent,
                          onChanged: (enabled) => prefs.setNotificationsEnabled(
                            enabled,
                            schedules: schedulesProvider.allSchedules,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: colors.divider),
                  _SettingsRow(
                    key: const ValueKey<String>('profile-guide-row'),
                    icon: Icons.auto_stories_outlined,
                    title: 'App guide & walkthrough',
                    subtitle: 'See how Caretendy works with visual examples',
                    onTap: () => context.push(AppRoutes.guide),
                  ),
                  Divider(height: 1, color: colors.divider),
                  _SettingsRow(
                    key: const ValueKey<String>('profile-about-row'),
                    icon: Icons.info_outline_rounded,
                    title: 'About Caretendy',
                    subtitle: 'Personal asset & maintenance logbook',
                    trailingText: 'v1.0.0',
                    onTap: () => _showAboutSheet(context),
                  ),
                  if (kDebugMode) ...[
                    Divider(height: 1, color: colors.divider),
                    _SettingsRow(
                      icon: Icons.palette_outlined,
                      title: 'Design System Gallery',
                      subtitle: 'Developer component preview (debug only)',
                      onTap: () => context.push(AppRoutes.designSystem),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Sign Out
            SecondaryButton(
              key: const ValueKey<String>('profile-sign-out-btn'),
              label: 'Sign out',
              icon: Icons.logout_rounded,
              isLoading: auth.isBusy,
              onPressed: () async {
                final confirmed = await ConfirmDialog.show(
                  context,
                  title: 'Sign out of Caretendy?',
                  message: 'You will need to sign in again to access your personal asset logbook.',
                  confirmLabel: 'Sign out',
                  isDestructive: true,
                );
                if (!confirmed || !context.mounted) return;
                await context.read<AuthProvider>().signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  const _ThemeOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppPressable(
      isSelected: selected,
      borderRadius: AppRadius.control,
      onPressed: onTap,
      child: AnimatedContainer(
        duration: AppMotion.effective(context, AppMotion.fast),
        curve: AppMotion.standardCurve,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.surfaceWarm : colors.surfaceElevated,
          borderRadius: AppRadius.control,
          border: Border.all(
            color: selected ? colors.warmAccent : colors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? colors.warmAccent : colors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: selected ? colors.textPrimary : colors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final row = Padding(
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailingText != null)
            Text(
              trailingText!,
              style: AppTypography.labelLarge.copyWith(
                color: colors.textSecondary,
              ),
            ),
          if (onTap != null) ...[
            if (trailingText != null) const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.textDisabled,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return row;

    return AppPressable(
      onPressed: onTap,
      borderRadius: AppRadius.card,
      child: row,
    );
  }
}

Future<void> _showCurrencyPicker(
  BuildContext context,
  PreferencesProvider prefs,
) async {
  final colors = context.colors;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: AppSpacing.screenAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select display currency',
                style: AppTypography.titleSmall.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Formats asset values, spending trends, and care logs.',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final item in PreferencesProvider.supportedCurrencies)
                AppPressable(
                  key: ValueKey<String>('currency-option-${item.code}'),
                  isSelected: prefs.currencyCode == item.code,
                  borderRadius: AppRadius.control,
                  onPressed: () {
                    prefs.setCurrencyCode(item.code);
                    Navigator.of(sheetCtx).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.label,
                            style: AppTypography.body.copyWith(
                              color: colors.textPrimary,
                              fontWeight: prefs.currencyCode == item.code
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (prefs.currencyCode == item.code)
                          Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: colors.warmAccent,
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _showAboutSheet(BuildContext context) async {
  final colors = context.colors;
  final brightness = Theme.of(context).brightness;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: AppSpacing.screenAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.surfaceWarm,
                      borderRadius: AppRadius.cardCompact,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AppAssets.brandMarkSvg(brightness),
                      width: 28,
                      height: 28,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Caretendy',
                          style: AppTypography.titleSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'Keep What Matters in Good Shape.',
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Divider(height: 1, color: colors.divider),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Version',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    'Version 1.0.0',
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Track personal belongings, warranty timelines, recurring care schedules, and maintenance costs in one calm logbook.',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
