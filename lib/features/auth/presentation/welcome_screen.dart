import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/language_switch.dart';

/// Landing page for logged-out visitors: a short intro, then Log in / Join now.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    final steps = [
      (Icons.add_box_outlined, l10n.step1Title, l10n.step1Text),
      (Icons.near_me_outlined, l10n.step2Title, l10n.step2Text),
      (Icons.handshake_outlined, l10n.step3Title, l10n.step3Text),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            const Row(children: [BrandMark(), Spacer(), LanguageSwitch()]),
            const SizedBox(height: 36),
            Text(l10n.heroEyebrow, style: text.labelLarge!.copyWith(color: AppColors.accentInk)),
            const SizedBox(height: 8),
            Text(l10n.heroTitle, style: text.displaySmall!.copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            Text(l10n.appTagline, style: text.bodyLarge!.copyWith(color: AppColors.muted)),
            const SizedBox(height: 28),
            FilledButton(
              style: AppButtonStyles.accent,
              onPressed: () => context.push(AppRoutes.register),
              child: Text(l10n.joinNow),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push(AppRoutes.login),
              child: Text(l10n.logIn),
            ),
            const SizedBox(height: 36),
            Text(l10n.howTitle, style: text.headlineSmall),
            const SizedBox(height: 12),
            for (final (index, (icon, title, body)) in steps.indexed) ...[
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
                      child: Icon(icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.stepLabel(index + 1),
                            style: text.labelMedium!.copyWith(color: AppColors.accentInk),
                          ),
                          Text(title, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(body, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
