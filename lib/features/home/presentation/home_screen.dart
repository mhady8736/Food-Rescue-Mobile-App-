import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/firebase_status_badge.dart';
import '../../../shared/widgets/language_switch.dart';
import '../../../shared/widgets/status_badge.dart';
import 'widgets/color_palette.dart';
import 'widgets/donation_preview_card.dart';

/// Temporary home screen: shows the brand colors, fonts, buttons, cards and
/// right-to-left layout, so we can check the design foundation. It will be
/// replaced by the real home screen later.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const _BrandMark(),
            const SizedBox(width: 10),
            Flexible(child: Text(l10n.appName, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: const [LanguageSwitch(), SizedBox(width: 16)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusBadge(label: l10n.previewBanner),
                // Debug builds only: is the app talking to the Firebase emulators?
                const FirebaseStatusBadge(),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Hero: eyebrow, title, tagline.
          Text(
            l10n.heroEyebrow,
            style: text.labelLarge!.copyWith(color: AppColors.accentInk, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(l10n.heroTitle, style: text.headlineLarge!.copyWith(color: AppColors.primary)),
          const SizedBox(height: 12),
          Text(l10n.appTagline, style: text.bodyLarge!.copyWith(color: AppColors.muted)),

          _Section(
            title: l10n.sectionButtons,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(onPressed: () {}, child: Text(l10n.browseCta)),
                const SizedBox(height: 12),
                FilledButton(onPressed: () {}, style: AppButtonStyles.accent, child: Text(l10n.joinCta)),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () {}, child: Text(l10n.impactCta)),
                const SizedBox(height: 4),
                TextButton(onPressed: () {}, child: Text(l10n.logIn)),
              ],
            ),
          ),

          _Section(
            title: l10n.sectionInputs,
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),

          _Section(
            title: l10n.sectionCards,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DonationPreviewCard(),
                const SizedBox(height: 24),
                Text(l10n.howTitle, style: text.headlineSmall!.copyWith(color: AppColors.primary)),
                const SizedBox(height: 12),
                _StepCard(number: 1, title: l10n.step1Title, body: l10n.step1Text),
                const SizedBox(height: 12),
                _StepCard(number: 2, title: l10n.step2Title, body: l10n.step2Text),
                const SizedBox(height: 12),
                _StepCard(number: 3, title: l10n.step3Title, body: l10n.step3Text),
              ],
            ),
          ),

          _Section(
            title: l10n.sectionBadges,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(label: l10n.statusAvailable),
                StatusBadge(label: l10n.statusReserved, tone: BadgeTone.warning),
                StatusBadge(label: l10n.statusExpired, tone: BadgeTone.danger),
                Chip(label: Text(l10n.foodTypeBakery)),
                Chip(label: Text(l10n.foodTypeCookedMeals)),
                Chip(label: Text(l10n.foodTypeFruitsVegetables)),
              ],
            ),
          ),

          _Section(title: l10n.sectionColors, child: const ColorPalette()),
        ],
      ),
    );
  }
}

/// A titled block of the preview screen.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppColors.primary)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Small dark green square with a leaf, next to the app name.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.eco_outlined, color: AppColors.mint, size: 20),
    );
  }
}

/// One "How it works" step.
class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
            child: Text(
              '$number',
              style: text.titleLarge!.copyWith(color: AppColors.primary, height: 1),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.stepLabel(number),
                  style: text.labelMedium!.copyWith(color: AppColors.accentInk),
                ),
                Text(title, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(body, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
