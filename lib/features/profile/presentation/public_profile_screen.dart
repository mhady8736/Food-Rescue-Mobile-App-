import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/star_rating.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../donations/application/donation_providers.dart';
import '../../donations/presentation/widgets/donation_card.dart';
import '../../reservations/presentation/reservation_labels.dart';
import '../../reviews/application/review_providers.dart';
import '../../reviews/domain/review.dart';
import 'profile_labels.dart';

/// Someone's public profile (website: /users/[id]): name, role, member since, rating,
/// the reviews they received and, for donors, what they offer right now.
/// Never their email, phone, address or location: those are not in `users/{uid}`.
/// Suspended accounts have no public profile (website: 404).
class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(userDocProvider(uid));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.publicProfileTitle)),
      body: switch (user) {
        AsyncValue(value: final u?) when !u.isSuspended => _Profile(user: u),
        AsyncValue(hasValue: true) => Padding(
          padding: const EdgeInsets.all(20),
          child: EmptyState(icon: Icons.person_off_outlined, title: l10n.profileUnavailable),
        ),
        AsyncValue(:final error?) => Padding(
          padding: const EdgeInsets.all(20),
          child: FormMessage(friendlyError(l10n, error)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// What everyone may see of a user: name, role, rating and reviews (never phone or email).
class _Profile extends ConsumerWidget {
  const _Profile({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final isDonor = user.role == UserRole.donor;
    final reviews = ref.watch(reviewsForProvider(user.uid));
    final donations = isDonor ? ref.watch(availableDonationsOfProvider(user.uid)) : null;
    final now = DateTime.now();
    final average = user.ratingAverage;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(),
                      style: text.headlineSmall!.copyWith(color: AppColors.mint),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: text.headlineSmall),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusBadge(label: l10n.roleName(user.role)),
                            if (user.createdAt != null)
                              Text(
                                l10n.memberSinceText(user.createdAt!),
                                style: text.bodySmall!.copyWith(color: AppColors.muted),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isDonor) ...[
                const Divider(height: 28),
                if (average == null)
                  Text(l10n.noReviews, style: text.bodyMedium!.copyWith(color: AppColors.muted))
                else
                  Row(
                    children: [
                      Text(
                        l10n.ratingNumber(average),
                        style: text.headlineMedium!.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stars(value: average, size: 22),
                            Text(
                              l10n.ratingBasedOn(user.ratingCount),
                              style: text.bodySmall!.copyWith(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
        if (donations != null) ...[
          const SizedBox(height: 24),
          Text(l10n.availableNowTitle, style: text.titleLarge),
          const SizedBox(height: 10),
          switch (donations) {
            AsyncValue(value: final list?) when list.isNotEmpty => Column(
              children: [
                for (final d in list) ...[
                  DonationCard(donation: d, now: now, onTap: () => context.push(AppRoutes.donation(d.id))),
                  const SizedBox(height: 10),
                ],
              ],
            ),
            AsyncValue(hasValue: true) => EmptyState(icon: Icons.shopping_basket_outlined, title: l10n.noAvailableNow),
            AsyncValue(:final error?) => FormMessage(friendlyError(l10n, error)),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ],
        const SizedBox(height: 24),
        Text(l10n.reviewsTitle, style: text.titleLarge),
        const SizedBox(height: 10),
        switch (reviews) {
          AsyncValue(value: final list?) when list.isNotEmpty => Column(
            children: [
              for (final r in list) ...[_ReviewTile(review: r), const SizedBox(height: 10)],
            ],
          ),
          AsyncValue(hasValue: true) => EmptyState(icon: Icons.format_quote_outlined, title: l10n.noReviewsReceived),
          AsyncValue(:final error?) => FormMessage(friendlyError(l10n, error)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

/// One review: stars, comment, who wrote it and for which food.
class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(review.reviewerName, style: text.titleSmall)),
              Stars(value: review.rating.toDouble(), size: 16),
            ],
          ),
          if (review.createdAt != null)
            Text(
              l10n.timeAgo(review.createdAt!, DateTime.now()),
              style: text.bodySmall!.copyWith(color: AppColors.subtle),
            ),
          if (review.comment != null) ...[const SizedBox(height: 8), Text(review.comment!, style: text.bodyMedium)],
          const SizedBox(height: 6),
          Text(
            l10n.reviewFor(review.donationDescription),
            style: text.bodySmall!.copyWith(color: AppColors.muted),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
