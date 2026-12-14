import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../domain/donation.dart';
import '../donation_labels.dart';

/// The donation photo, or a soft placeholder with the food type's icon.
class DonationImage extends StatelessWidget {
  DonationImage({super.key, required Donation donation, this.iconSize = 36})
    : imageUrl = donation.imageUrl,
      foodType = donation.foodType;

  /// For places that only have the photo link and the food type (a reservation's snapshot).
  const DonationImage.of({super.key, required this.imageUrl, required this.foodType, this.iconSize = 36});

  final String? imageUrl;
  final FoodType foodType;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.mint.withValues(alpha: 0.55),
      child: Center(
        child: Icon(iconFor(foodType), size: iconSize, color: AppColors.mintInk),
      ),
    );
    final url = imageUrl;
    if (url == null || url.isEmpty) return placeholder;

    return Semantics(
      image: true,
      label: context.l10n.photoOf(context.l10n.foodType(foodType)),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Stack(
                fit: StackFit.expand,
                children: [
                  placeholder,
                  const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ],
              ),
      ),
    );
  }
}

/// A donation in a list: photo, food type, quantity, donor, distance and expiry.
///
/// [showStatus] is for the donor's own list (badge instead of the donor name).
class DonationCard extends StatelessWidget {
  const DonationCard({
    super.key,
    required this.donation,
    required this.now,
    required this.onTap,
    this.km,
    this.showStatus = false,
    this.trailing,
  });

  final Donation donation;
  final DateTime now;
  final double? km;
  final bool showStatus;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final status = donation.statusAt(now);
    final expiring = status == DonationStatus.available;

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox.square(dimension: 92, child: DonationImage(donation: donation)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.foodType(donation.foodType),
                            style: text.titleMedium!.copyWith(color: AppColors.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (showStatus) StatusBadge(label: l10n.status(status), tone: toneFor(status)),
                        ?trailing,
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.quantity(donation.quantity, donation.unit),
                      style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (!showStatus) ...[
                      const SizedBox(height: 2),
                      Text(
                        donation.donorName,
                        style: text.bodySmall!.copyWith(color: AppColors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else ...[
                      const SizedBox(height: 2),
                      Text(
                        donation.description,
                        style: text.bodySmall!.copyWith(color: AppColors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (km != null) _Fact(Icons.near_me_outlined, l10n.distance(km!)),
                        if (expiring || !showStatus)
                          _Fact(
                            Icons.schedule,
                            l10n.expiresIn(donation.expiryTime, now),
                            color: donation.expiryTime.difference(now).inHours < 3
                                ? AppColors.accentInk
                                : AppColors.muted,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, {this.color = AppColors.muted});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelMedium!.copyWith(color: color)),
      ],
    );
  }
}
