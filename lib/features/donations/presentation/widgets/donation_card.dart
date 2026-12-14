import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../profile/presentation/widgets/donor_rating.dart';
import '../../domain/donation.dart';
import '../donation_labels.dart';

/// The donation photo. Without one (or while it loads, or if it fails), the food type's
/// stock photo, like the website. Photos are cached on the phone (cached_network_image)
/// and decoded at the size they are shown, so long lists stay light on memory.
class DonationImage extends StatelessWidget {
  DonationImage({super.key, required Donation donation, this.iconSize = 36})
    : imageUrl = donation.imageUrl,
      foodType = donation.foodType;

  /// For places that only have the photo link and the food type (a reservation's snapshot).
  const DonationImage.of({super.key, required this.imageUrl, required this.foodType, this.iconSize = 36});

  final String? imageUrl;
  final FoodType foodType;

  /// Kept for callers; the stock photos replaced the icon placeholder.
  final double iconSize;

  /// The bundled photo for a food type (credits: assets/images/CREDITS.md).
  static String stockPhoto(FoodType type) => 'assets/images/food/${type.wire}.webp';

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.photoOf(context.l10n.foodType(foodType));
    return LayoutBuilder(
      builder: (context, box) {
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final px = box.maxWidth.isFinite ? (box.maxWidth * ratio).round() : null;
        final stock = Image.asset(stockPhoto(foodType), fit: BoxFit.cover, cacheWidth: px);
        final url = imageUrl;
        return Semantics(
          image: true,
          label: label,
          child: url == null || url.isEmpty
              ? stock
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  memCacheWidth: px,
                  fadeInDuration: const Duration(milliseconds: 200),
                  placeholder: (_, _) => stock,
                  errorWidget: (_, _, _) => stock,
                ),
        );
      },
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
                      DonorRatingLine(donorId: donation.donorId, donorName: donation.donorName),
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
