import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/geo/geo.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/location_prompt.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/application/session.dart';
import '../../donations/application/donation_providers.dart';
import '../../donations/domain/donation.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../donations/presentation/widgets/donation_card.dart';
import '../../reservations/application/reservation_providers.dart';
import '../../reservations/domain/reservation.dart';
import '../../reservations/presentation/reservation_labels.dart';
import '../application/dashboard_providers.dart';
import '../domain/dashboard_stats.dart';
import 'widgets/dashboard_parts.dart';

/// Receiver home (website: ReceiverView): my numbers, my active reservations and the
/// nearest food. Distance uses the location saved in my profile, or the phone's
/// location when I tap "Use my location" (we never pop a permission dialog by ourselves here).
class ReceiverDashboardView extends ConsumerStatefulWidget {
  const ReceiverDashboardView({super.key});

  @override
  ConsumerState<ReceiverDashboardView> createState() => _ReceiverDashboardViewState();
}

class _ReceiverDashboardViewState extends ConsumerState<ReceiverDashboardView> {
  /// The phone's location, kept for this app run once the person shared it.
  static GeoPoint2? _phoneLocation;
  bool _locating = false;

  Future<void> _locate() async {
    setState(() => _locating = true);
    final point = await askForLocation(context, ref);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (point != null) _phoneLocation = point;
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(completedPickupsProvider);
    ref.invalidate(availableDonationsProvider);
    await Future.wait([
      ref.read(completedPickupsProvider.future).catchError((_) => 0),
      ref.read(availableDonationsProvider.future).catchError((_) => const <Donation>[]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reservations = ref.watch(myReservationsProvider);
    final available = ref.watch(availableDonationsProvider);
    final completed = ref.watch(completedPickupsProvider);
    final saved = ref.watch(myPrivateProfileProvider).value?.location;
    final me = _phoneLocation ?? saved;

    final browseButton = FilledButton.icon(
      style: AppButtonStyles.accent,
      icon: const Icon(Icons.search),
      label: Text(l10n.browseFood),
      onPressed: () => context.go(AppRoutes.browse),
    );

    final error = reservations.error ?? available.error;
    if (error != null && (!reservations.hasValue || !available.hasValue)) {
      return DashboardScaffold(
        intro: l10n.homeReceiverText,
        onRefresh: _refresh,
        children: [FormMessage(friendlyError(l10n, error))],
      );
    }
    if (!reservations.hasValue || !available.hasValue) {
      return DashboardScaffold(
        intro: l10n.homeReceiverText,
        onRefresh: _refresh,
        children: const [
          SizedBox(height: 40),
          SkeletonList(count: 3, padding: EdgeInsets.zero, shrinkWrap: true),
        ],
      );
    }

    final now = DateTime.now();
    final data = receiverDashboard(reservations: reservations.value!, available: available.value!, now: now, me: me);

    return DashboardScaffold(
      intro: l10n.homeReceiverText,
      onRefresh: _refresh,
      children: [
        StatGrid(
          children: [
            StatCard(
              icon: Icons.event_available_outlined,
              label: l10n.statActiveReservations,
              value: Text('${data.active.length}'),
              onTap: () => context.go(AppRoutes.reservations),
            ),
            StatCard(
              icon: Icons.inventory_outlined,
              label: l10n.statCompletedPickups,
              value: Text(completed.hasValue ? '${completed.value!}' : '–'),
            ),
            StatCard(
              icon: Icons.near_me_outlined,
              label: me == null ? l10n.statAvailableNow : l10n.statNearMe,
              value: Text('${data.nearbyCount}'),
              note: me == null ? null : l10n.withinKm(nearbyKm),
              highlight: data.nearbyCount > 0,
              onTap: () => context.go(AppRoutes.browse),
            ),
          ],
        ),
        const SizedBox(height: 16),
        browseButton,
        SectionHeader(
          title: l10n.myActiveReservationsTitle,
          action: data.active.isEmpty ? null : l10n.manageReservations,
          onAction: () => context.go(AppRoutes.reservations),
        ),
        if (data.active.isEmpty)
          EmptyState(
            icon: Icons.shopping_basket_outlined,
            title: l10n.noActiveReservationsTitle,
            text: l10n.noActiveReservationsText,
          )
        else
          for (final r in data.active) ...[_ActiveTile(reservation: r), const SizedBox(height: 10)],
        SectionHeader(
          title: me == null ? l10n.soonestTitle : l10n.nearestTitle,
          action: l10n.seeAll,
          onAction: () => context.go(AppRoutes.browse),
        ),
        if (me == null) ...[_LocationHint(locating: _locating, onUse: _locate), const SizedBox(height: 12)],
        if (data.nearest.isEmpty)
          EmptyState(icon: Icons.no_food_outlined, title: l10n.emptyTitle, text: l10n.emptyText)
        else
          for (final item in data.nearest) ...[
            DonationCard(
              donation: item.donation,
              now: now,
              km: item.km,
              onTap: () => context.push(AppRoutes.donation(item.donation.id)),
            ),
            const SizedBox(height: 12),
          ],
        const ImpactLinkCard(),
      ],
    );
  }
}

/// One of my reservations: what, from whom, its status and when to pick it up.
class _ActiveTile extends StatelessWidget {
  const _ActiveTile({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = reservation;
    final d = r.donation;
    final confirmed = r.status == ReservationStatus.confirmed;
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
                  Expanded(child: Text(l10n.what(d.quantity, d.unit, d.foodType), style: text.titleSmall)),
                  StatusBadge(
                    label: l10n.reservationStatus(r.status),
                    tone: confirmed ? BadgeTone.success : BadgeTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('${l10n.donatedBy} ${r.donorName}', style: text.bodyMedium!.copyWith(color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Expanded(child: Text(l10n.pickupRange(d.pickupStart, d.pickupEnd), style: text.bodySmall)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Offers to use the location, so "nearest" can mean something.
class _LocationHint extends StatelessWidget {
  const _LocationHint({required this.locating, required this.onUse});

  final bool locating;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        const Icon(Icons.location_off_outlined, color: AppColors.accentInk, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(l10n.dashboardLocationHint, style: Theme.of(context).textTheme.bodySmall)),
        TextButton(
          onPressed: locating ? null : onUse,
          child: locating
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.useMyLocation),
        ),
      ],
    );
  }
}
