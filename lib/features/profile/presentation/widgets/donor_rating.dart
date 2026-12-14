import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/application/session.dart';
import '../profile_labels.dart';

/// "Mona · ★ 4.5 (3 reviews)" under a donation: the donor's live rating.
/// One read per donor (Firestore keeps it, so a list with the same donor reads it once).
class DonorRatingLine extends ConsumerWidget {
  const DonorRatingLine({super.key, required this.donorId, required this.donorName, this.style});

  final String donorId;
  final String donorName;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final donor = ref.watch(userDocProvider(donorId)).value;
    final average = donor?.ratingAverage;
    final base = style ?? Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.muted);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: donorName),
          if (average != null) ...[
            const TextSpan(text: '  ·  '),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.star_rounded, size: 15, color: AppColors.accentInk),
            ),
            TextSpan(
              text: ' ${l10n.ratingNumber(average)} (${l10n.reviewCountShort(donor!.ratingCount)})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
      style: base,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
