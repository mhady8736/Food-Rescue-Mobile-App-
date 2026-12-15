import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/star_rating.dart';
import '../../reservations/domain/reservation.dart';
import '../application/review_providers.dart';
import 'rate_donor_sheet.dart';

/// Under a completed pickup:
/// * receiver, not rated yet: "How was it? Rate {donor}" with a button;
/// * after rating: "You rated 4 stars" (the donor sees "Bob rated you 4 stars").
class ReviewSection extends ConsumerWidget {
  const ReviewSection({super.key, required this.reservation, required this.myUid});

  final Reservation reservation;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = reservation;
    final iAmReceiver = r.receiverId == myUid;

    if (!r.reviewed) {
      if (!iAmReceiver) return const SizedBox.shrink();
      return _Box(
        color: AppColors.accentSoft.withValues(alpha: 0.5),
        child: Row(
          children: [
            const Icon(Icons.star_outline_rounded, color: AppColors.accentInk),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.rateDonorPrompt(r.donorName), style: text.bodyMedium)),
            const SizedBox(width: 8),
            FilledButton(onPressed: () => showRateDonorSheet(context, r), child: Text(l10n.rateAction)),
          ],
        ),
      );
    }

    // Only read the review once we know there is one.
    final review = ref.watch(reviewProvider(r.id)).value;
    if (review == null) return const SizedBox.shrink();
    return _Box(
      color: AppColors.mint.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stars(value: review.rating.toDouble(), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  iAmReceiver ? l10n.youRated(review.rating) : l10n.theyRatedYou(review.reviewerName, review.rating),
                  style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (review.comment != null) ...[
            const SizedBox(height: 6),
            Text('“${review.comment!}”', style: text.bodyMedium!.copyWith(color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

/// A soft colored box.
class _Box extends StatelessWidget {
  const _Box({required this.child, required this.color});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Padding(padding: const EdgeInsets.all(12), child: child),
  );
}
