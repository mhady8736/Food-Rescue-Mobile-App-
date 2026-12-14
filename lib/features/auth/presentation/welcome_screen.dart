import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/language_switch.dart';
import '../../../shared/widgets/photo_credits.dart';
import '../../impact/application/impact_providers.dart';

/// Landing page for logged-out visitors, like the website's home page: a photo hero,
/// live numbers (real ones, from the Impact page), how it works, who it is for, and
/// Join / Log in. Photos come from the website (credits in assets/images/CREDITS.md).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    final steps = [
      ('assets/images/step-post.webp', l10n.step1Title, l10n.step1Text),
      ('assets/images/step-reserve.webp', l10n.step2Title, l10n.step2Text),
      ('assets/images/step-pickup.webp', l10n.step3Title, l10n.step3Text),
    ];

    final statusBar = MediaQuery.paddingOf(context).top;
    // The hero photo is dark: light status-bar icons, on a dark strip so they stay
    // readable (and nothing scrolls under them) when the light part of the page is up.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.zero,
              children: [
                const _Hero(),
                const Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 0), child: _LiveNumbers()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(header: true, child: Text(l10n.howTitle, style: text.headlineSmall)),
                      const SizedBox(height: 14),
                      for (final (i, (photo, title, body)) in steps.indexed) ...[
                        _PhotoCard(photo: photo, eyebrow: l10n.stepLabel(i + 1), title: title, text: body),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 18),
                      _PhotoCard(
                        photo: 'assets/images/donor-chef.webp',
                        eyebrow: l10n.forDonorsEyebrow,
                        title: l10n.forDonorsTitle,
                        text: l10n.forDonorsText,
                        tall: true,
                      ),
                      const SizedBox(height: 14),
                      _PhotoCard(
                        photo: 'assets/images/receivers-kitchen.webp',
                        eyebrow: l10n.forReceiversEyebrow,
                        title: l10n.forReceiversTitle,
                        text: l10n.forReceiversText,
                        tall: true,
                      ),
                      const SizedBox(height: 28),
                      const _CallToAction(),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => showPhotoCredits(context),
                          icon: const Icon(Icons.photo_library_outlined, size: 18),
                          label: Text(l10n.photoCredits),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: statusBar,
              child: const ColoredBox(color: Color(0xE6012D1D)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width bakery photo under a dark green fade, with the title and the two buttons.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/hero-bakery.webp', fit: BoxFit.cover, semanticLabel: l10n.heroPhotoLabel),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99012D1D), Color(0xCC012D1D), Color(0xF2012D1D)],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, top + 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const BrandMark(size: 36, nameColor: AppColors.white),
                  const Spacer(),
                  DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(40)),
                    child: const LanguageSwitch(),
                  ),
                ],
              ),
              const SizedBox(height: 56),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0x33FFFFFF),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: const Color(0x55FFFFFF)),
                  ),
                  child: Text(l10n.heroEyebrow, style: text.labelLarge!.copyWith(color: AppColors.white)),
                ),
              ),
              const SizedBox(height: 14),
              Text(l10n.heroTitle, style: text.displaySmall!.copyWith(color: AppColors.white, height: 1.15)),
              const SizedBox(height: 12),
              Text(l10n.appTagline, style: text.bodyLarge!.copyWith(color: const Color(0xE6FFFFFF))),
              const SizedBox(height: 28),
              FilledButton(
                style: AppButtonStyles.accent,
                onPressed: () => context.push(AppRoutes.register),
                child: Text(l10n.joinNow),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.white, width: 1.5),
                ),
                onPressed: () => context.push(AppRoutes.login),
                child: Text(l10n.logIn),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Two real numbers from the Impact page, and the way to it. Hidden until loaded,
/// and simply left out if there is nothing to show yet (or no connection).
class _LiveNumbers extends ConsumerWidget {
  const _LiveNumbers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(impactProvider).value;
    final count = NumberFormat.decimalPattern(l10n.localeName);

    Widget number(String value, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: text.headlineMedium!.copyWith(color: AppColors.primary)),
          Text(label, style: text.bodySmall!.copyWith(color: AppColors.muted)),
        ],
      ),
    );

    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.outlineSoft),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.impact),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
          child: Row(
            children: [
              if (stats != null && stats.completedPickups + stats.totalDonations > 0) ...[
                number(count.format(stats.completedPickups), l10n.kpiCompletedPickups),
                number(count.format(stats.totalDonations), l10n.kpiDonationsShared),
              ] else
                Expanded(
                  child: Text(l10n.impactCardText, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
                ),
              const SizedBox(width: 8),
              Column(
                children: [
                  const Icon(Icons.insights, color: AppColors.secondary),
                  Text(l10n.seeImpactShort, style: text.labelMedium!.copyWith(color: AppColors.secondary)),
                ],
              ),
              const Icon(Icons.chevron_right, color: AppColors.subtle),
            ],
          ),
        ),
      ),
    );
  }
}

/// A photo on top, then a small eyebrow, a title and a line of text.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.photo,
    required this.eyebrow,
    required this.title,
    required this.text,
    this.tall = false,
  });

  final String photo;
  final String eyebrow;
  final String title;
  final String text;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.outlineSoft),
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: tall ? 4 / 3 : 16 / 9,
              // Decorative: the text below says everything.
              child: ExcludeSemantics(
                child: Image.asset(
                  photo,
                  fit: BoxFit.cover,
                  cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(eyebrow, style: style.labelMedium!.copyWith(color: AppColors.accentInk)),
                  const SizedBox(height: 2),
                  Text(title, style: style.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(text, style: style.bodyMedium!.copyWith(color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dark green closing block, like the website's footer call to action.
class _CallToAction extends StatelessWidget {
  const _CallToAction();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.ctaTitle,
            style: text.headlineSmall!.copyWith(color: AppColors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.ctaText,
            style: text.bodyMedium!.copyWith(color: const Color(0xD9FFFFFF)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: AppButtonStyles.accent,
            onPressed: () => context.push(AppRoutes.register),
            child: Text(l10n.joinNow),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.mint),
            onPressed: () => context.push(AppRoutes.impact),
            child: Text(l10n.seeImpact),
          ),
        ],
      ),
    );
  }
}
