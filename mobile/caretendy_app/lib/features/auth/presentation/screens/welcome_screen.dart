import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Tactile Logbook onboarding & welcome entry screen.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: Brand mark + subtle theme switcher
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.brandMarkSvg(brightness),
                        width: 34,
                        height: 34,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Caretendy',
                        style: AppTypography.title.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  AppPressable(
                    key: const ValueKey<String>('welcome-theme-toggle'),
                    semanticLabel: brightness == Brightness.dark
                        ? 'Switch to light theme'
                        : 'Switch to dark theme',
                    borderRadius: AppRadius.full,
                    onPressed: () => themeProvider.toggleLightDark(brightness),
                    child: Center(
                      child: Icon(
                        brightness == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  children: [
                    // Tactile hero card featuring Caretendy's editorial tone
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: colors.surfaceWarm,
                        borderRadius: AppRadius.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERSONAL CARE LOGBOOK',
                            style: AppTypography.caption.copyWith(
                              color: colors.warmAccent,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Keep what matters in good shape.',
                            style: AppTypography.displayMobile.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Organize your personal belongings, stay ahead of routine maintenance, and log service history in one calm space.',
                            style: AppTypography.body.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const _WelcomeHighlightRow(
                      icon: Icons.inventory_2_outlined,
                      title: 'Every asset in one place',
                      subtitle: 'Track warranties, purchase details, and care notes for electronics, appliances, and gear.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _WelcomeHighlightRow(
                      icon: Icons.event_repeat_rounded,
                      title: 'Clear maintenance schedules',
                      subtitle: 'See what is overdue, due today, or coming up next without noisy clutter.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _WelcomeHighlightRow(
                      icon: Icons.receipt_long_outlined,
                      title: 'Honest care history & costs',
                      subtitle: 'Record completed servicing and understand what you spend over time.',
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                key: const ValueKey<String>('welcome-get-started-btn'),
                label: 'Get started',
                onPressed: () => context.push(AppRoutes.register),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                key: const ValueKey<String>('welcome-sign-in-btn'),
                label: 'I already have an account',
                onPressed: () => context.push(AppRoutes.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHighlightRow extends StatelessWidget {
  const _WelcomeHighlightRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: AppRadius.cardCompact,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: colors.warmAccent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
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
