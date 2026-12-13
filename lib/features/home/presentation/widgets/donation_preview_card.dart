import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';

/// A sample donation card with made-up data, to preview the listing card style:
/// picture area, frosted location pill, status badge, details and actions.
class DonationPreviewCard extends StatelessWidget {
  const DonationPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Picture area (a placeholder until we have real photos).
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: [AppColors.accentSoft, AppColors.mint],
                        ),
                      ),
                      child: Center(
                        child: Icon(Icons.bakery_dining_outlined, size: 64, color: AppColors.accentInk),
                      ),
                    ),
                  ),
                  // "Start"/"end" instead of left/right, so they swap sides in Arabic.
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: _GlassPill(label: '${l10n.districtZamalek} • ${l10n.kmAway('1.2')}'),
                  ),
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: StatusBadge(label: l10n.statusAvailable),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.foodTypeBakery, style: text.labelMedium!.copyWith(color: AppColors.secondary)),
                const SizedBox(height: 4),
                Text(l10n.sampleDonationTitle, style: text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${l10n.donorLabel}: ${l10n.sampleDonorName}',
                  style: text.bodyMedium!.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _Meta(icon: Icons.restaurant_outlined, label: l10n.portionsCount(24)),
                    _Meta(
                      icon: Icons.schedule,
                      label: l10n.expiresInHours(3),
                      color: AppColors.accentInk,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(onPressed: () {}, child: Text(l10n.reserveNow)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                        child: Text(l10n.viewDetails),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted glass pill shown on top of the picture.
class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const ShapeDecoration(
        color: Color(0xBFFFFFFF), // white at 75%
        shape: StadiumBorder(side: BorderSide(color: Color(0x66FFFFFF))),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.place_outlined, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

/// Icon + short text, e.g. "24 portions".
class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label, this.color = AppColors.muted});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: color)),
      ],
    );
  }
}
