import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../auth/application/session.dart';
import '../../donations/application/donation_providers.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../profile/presentation/profile_labels.dart';
import '../../reservations/application/reservation_providers.dart';
import '../../reservations/domain/reservation.dart';
import '../../reservations/presentation/reservation_labels.dart';
import '../../reservations/presentation/widgets/reservation_card.dart';
import '../application/dashboard_providers.dart';
import '../domain/dashboard_stats.dart';
import 'widgets/dashboard_parts.dart';

/// Donor home (website: DonorView): the numbers, the reservations waiting for me with a
/// Confirm button, and a big "Add a donation". New donors get a clear first step instead.
class DonorDashboardView extends ConsumerWidget {
  const DonorDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).user!;
    final donations = ref.watch(myDonationsProvider);
    final reservations = ref.watch(myReservationsProvider);
    final completed = ref.watch(completedPickupsProvider);

    Future<void> refresh() async {
      ref.invalidate(completedPickupsProvider);
      await ref.read(completedPickupsProvider.future).catchError((_) => 0);
    }

    final addButton = FilledButton.icon(
      style: AppButtonStyles.accent,
      icon: const Icon(Icons.add_circle_outline),
      label: Text(l10n.addDonation),
      onPressed: () => context.push(AppRoutes.addDonation),
    );

    final error = donations.error ?? reservations.error;
    if (error != null && (!donations.hasValue || !reservations.hasValue)) {
      return DashboardScaffold(
        intro: l10n.homeDonorText,
        onRefresh: refresh,
        children: [addButton, const SizedBox(height: 16), FormMessage(friendlyError(l10n, error))],
      );
    }
    if (!donations.hasValue || !reservations.hasValue) {
      return DashboardScaffold(
        intro: l10n.homeDonorText,
        onRefresh: refresh,
        children: [
          addButton,
          const SizedBox(height: 40),
          const SkeletonList(count: 3, padding: EdgeInsets.zero, shrinkWrap: true),
        ],
      );
    }

    final data = donorDashboard(donations: donations.value!, reservations: reservations.value!, now: DateTime.now());
    final average = user.ratingAverage;

    return DashboardScaffold(
      intro: l10n.homeDonorText,
      onRefresh: refresh,
      children: [
        addButton,
        const SizedBox(height: 18),
        StatGrid(
          children: [
            StatCard(
              icon: Icons.storefront_outlined,
              label: l10n.statActiveDonations,
              value: Text('${data.activeDonations}'),
              onTap: () => context.go(AppRoutes.myDonations),
            ),
            StatCard(
              icon: Icons.inventory_outlined,
              label: l10n.statCompletedPickups,
              value: Text(completed.hasValue ? '${completed.value!}' : '–'),
            ),
            StatCard(
              icon: Icons.notifications_active_outlined,
              label: l10n.statWaitingConfirm,
              value: Text('${data.pending.length}'),
              highlight: data.pending.isNotEmpty,
              note: data.pending.isNotEmpty ? l10n.needsAction : null,
              onTap: () => context.go(AppRoutes.reservations),
            ),
            StatCard(
              icon: Icons.star_outline_rounded,
              label: l10n.statMyRating,
              value: Text(average == null ? '–' : l10n.ratingNumber(average)),
              note: average == null ? l10n.noRatingYet : l10n.ratingBasedOn(user.ratingCount),
              onTap: () => context.push(AppRoutes.user(user.uid)),
            ),
          ],
        ),
        if (!data.hasDonations) ...[
          const SizedBox(height: 20),
          EmptyState(
            icon: Icons.volunteer_activism_outlined,
            title: l10n.firstDonationTitle,
            text: l10n.firstDonationText,
            action: addButton,
          ),
        ] else ...[
          SectionHeader(
            title: l10n.actionNeededTitle,
            dot: data.pending.isNotEmpty,
            action: l10n.manageReservations,
            onAction: () => context.go(AppRoutes.reservations),
          ),
          if (data.pending.isEmpty)
            EmptyState(icon: Icons.task_alt, title: l10n.nothingWaitingTitle, text: l10n.nothingWaitingText)
          else ...[
            Text(l10n.actionNeededText, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.muted)),
            const SizedBox(height: 10),
            for (final r in data.pending.take(dashboardPendingShown)) ...[
              _PendingTile(reservation: r),
              const SizedBox(height: 10),
            ],
            if (data.pending.length > dashboardPendingShown)
              TextButton(
                onPressed: () => context.go(AppRoutes.reservations),
                child: Text(l10n.seeAllWaiting(data.pending.length)),
              ),
          ],
        ],
        const ImpactLinkCard(),
      ],
    );
  }
}

/// One reservation waiting for me: who, what, when, and Confirm right here.
class _PendingTile extends ConsumerStatefulWidget {
  const _PendingTile({required this.reservation});

  final Reservation reservation;

  @override
  ConsumerState<_PendingTile> createState() => _PendingTileState();
}

class _PendingTileState extends ConsumerState<_PendingTile> {
  bool _busy = false;

  Future<void> _confirm() async {
    await runReservationAction(
      context,
      ref,
      widget.reservation,
      ReservationAction.confirm,
      onStart: () => setState(() => _busy = true),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = widget.reservation;
    final d = r.donation;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push(AppRoutes.reservation(r.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(r.receiverName, style: text.titleSmall)),
                  if (r.reservedAt != null)
                    Text(
                      l10n.timeAgo(r.reservedAt!, DateTime.now()),
                      style: text.bodySmall!.copyWith(color: AppColors.subtle),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${l10n.quantity(d.quantity, d.unit)} · ${l10n.foodType(d.foodType)}',
                style: text.bodyMedium!.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Expanded(child: Text(l10n.pickupRange(d.pickupStart, d.pickupEnd), style: text.bodySmall)),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  style: AppButtonStyles.accent,
                  onPressed: _busy ? null : _confirm,
                  icon: _busy
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: Text(l10n.actionConfirm),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
