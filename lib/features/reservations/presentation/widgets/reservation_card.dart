import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/open_external.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/application/session.dart';
import '../../../donations/application/donation_providers.dart';
import '../../../donations/presentation/donation_labels.dart';
import '../../../donations/presentation/widgets/donation_card.dart';
import '../../../home/application/dashboard_providers.dart';
import '../../../profile/presentation/widgets/donor_rating.dart';
import '../../../reviews/presentation/review_section.dart';
import '../../application/reservation_providers.dart';
import '../../data/reservation_repository.dart';
import '../../domain/reservation.dart';
import '../reservation_labels.dart';
import 'status_timeline.dart';

/// One reservation: the food, pickup window and place, the other person (and their
/// phone once confirmed), the timeline, and the buttons this person may use now.
/// Runs one step of a reservation (confirm, picked up, cancel) with the same questions
/// and messages wherever it is offered (the card, the donor dashboard). Cancelling and
/// "picked up" ask first; confirming doesn't (it can still be cancelled afterwards).
/// Returns true when it was done.
/// [onStart] runs once the person has said yes, right before the write (to show a spinner).
Future<bool> runReservationAction(
  BuildContext context,
  WidgetRef ref,
  Reservation r,
  ReservationAction action, {
  VoidCallback? onStart,
}) async {
  final me = ref.read(sessionProvider).user;
  if (me == null) return false;
  final l10n = context.l10n;
  final other = r.otherName(me.uid);

  if (action != ReservationAction.confirm) {
    final cancel = action == ReservationAction.cancel;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(cancel ? l10n.cancelReservationTitle : l10n.completeTitle),
        content: Text(cancel ? l10n.cancelReservationText(other) : l10n.completeText(other)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.keepIt)),
          FilledButton(
            style: cancel ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(cancel ? l10n.yesCancel : l10n.yesPickedUp),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return false;
  }

  final messenger = ScaffoldMessenger.of(context);
  onStart?.call();
  try {
    await ref.read(reservationRepositoryProvider).act(r.id, action, uid: me.uid, name: me.name);
    // A cancelled donation can go back on the Browse list, which loads once; a pickup
    // changes the dashboard's "completed pickups" count.
    if (context.mounted) {
      if (action == ReservationAction.cancel) ref.invalidate(availableDonationsProvider);
      if (action == ReservationAction.complete) ref.invalidate(completedPickupsProvider);
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (action) {
          ReservationAction.confirm => l10n.confirmedToast,
          ReservationAction.complete => l10n.completedToast,
          ReservationAction.cancel => l10n.cancelledToast,
        }),
      ),
    );
    return true;
  } catch (e) {
    debugPrint('[Reservation] ${action.name} failed: $e');
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    return false;
  }
}

class ReservationCard extends ConsumerStatefulWidget {
  const ReservationCard({super.key, required this.reservation, this.onTap});

  final Reservation reservation;

  /// Opens the reservation page (null on that page itself).
  final VoidCallback? onTap;

  @override
  ConsumerState<ReservationCard> createState() => _ReservationCardState();
}

class _ReservationCardState extends ConsumerState<ReservationCard> {
  ReservationAction? _busy;

  Future<void> _run(ReservationAction action) async {
    await runReservationAction(context, ref, widget.reservation, action, onStart: () => setState(() => _busy = action));
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = widget.reservation;
    final uid = ref.watch(sessionProvider.select((s) => s.authUser?.uid)) ?? '';
    final iAmDonor = r.isDonor(uid);
    final d = r.donation;
    final actions = r.actionsFor(uid);

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox.square(
            dimension: 72,
            child: DonationImage.of(imageUrl: d.imageUrl, foodType: d.foodType, iconSize: 30),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.foodType(d.foodType), style: text.titleMedium!.copyWith(color: AppColors.primary)),
              Text(l10n.quantity(d.quantity, d.unit), style: text.bodyMedium),
              if (r.reservedAt != null)
                Text(
                  l10n.reservedOn(l10n.dateTime(r.reservedAt!)),
                  style: text.bodySmall!.copyWith(color: AppColors.muted),
                ),
              const SizedBox(height: 6),
              StatusBadge(label: l10n.reservationStatus(r.status), tone: reservationTone(r.status)),
            ],
          ),
        ),
      ],
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 12),
              _Line(Icons.schedule, l10n.pickupLabel, l10n.pickupRange(d.pickupStart, d.pickupEnd)),
              _Line(Icons.place_outlined, l10n.addressLabel, d.address),
              const Divider(height: 20),
              _Person(reservation: r, myUid: uid),
              if (r.status == ReservationStatus.cancelled) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.cancelledByText(r, uid),
                  style: text.bodySmall!.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 16),
              StatusTimeline(reservation: r),
              // After the pickup: the receiver rates the donor once; both see the stars.
              if (r.status == ReservationStatus.completed) ...[
                const SizedBox(height: 12),
                ReviewSection(reservation: r, myUid: uid),
              ],
              if (actions.isNotEmpty || (!iAmDonor && r.status.isActive)) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    if (!iAmDonor && r.status.isActive)
                      OutlinedButton.icon(
                        onPressed: () => openDirections(context, d.location.lat, d.location.lng),
                        icon: const Icon(Icons.directions_outlined),
                        label: Text(l10n.getDirections),
                      ),
                    if (actions.contains(ReservationAction.cancel))
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                        onPressed: _busy != null ? null : () => _run(ReservationAction.cancel),
                        icon: _spinnerOr(ReservationAction.cancel, Icons.close),
                        label: Text(l10n.actionCancel),
                      ),
                    if (actions.contains(ReservationAction.confirm))
                      FilledButton.icon(
                        style: AppButtonStyles.accent,
                        onPressed: _busy != null ? null : () => _run(ReservationAction.confirm),
                        icon: _spinnerOr(ReservationAction.confirm, Icons.check),
                        label: Text(l10n.actionConfirm),
                      ),
                    if (actions.contains(ReservationAction.complete))
                      FilledButton.icon(
                        onPressed: _busy != null ? null : () => _run(ReservationAction.complete),
                        icon: _spinnerOr(ReservationAction.complete, Icons.task_alt),
                        label: Text(l10n.actionComplete),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _spinnerOr(ReservationAction action, IconData icon) => _busy == action
      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
      : Icon(icon);
}

/// The other person: name, role and, once the donor has confirmed, their phone.
class _Person extends ConsumerWidget {
  const _Person({required this.reservation, required this.myUid});

  final Reservation reservation;
  final String myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = reservation;
    final otherIsDonor = !r.isDonor(myUid);
    final name = r.otherName(myUid);

    Widget phone;
    if (!r.phonesVisible) {
      // Website rule: no phone before the donor confirms. We don't even ask Firestore
      // (the rules would refuse it anyway).
      phone = Row(
        children: [
          const Icon(Icons.lock_outline, size: 16, color: AppColors.muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(l10n.phoneAfterConfirm, style: text.bodySmall!.copyWith(color: AppColors.muted)),
          ),
        ],
      );
    } else {
      final card = ref.watch(contactProvider((r.id, r.otherId(myUid))));
      final number = card.value?.phone;
      phone = switch (card) {
        AsyncData() when number != null && number.isNotEmpty => Row(
          children: [
            const Icon(Icons.phone_outlined, size: 16, color: AppColors.secondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                number,
                // Phone numbers always read left to right, also in Arabic.
                textDirection: TextDirection.ltr,
                textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
                style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        AsyncLoading() => const SizedBox(height: 18, child: LinearProgressIndicator()),
        _ => Text(l10n.noPhoneOnFile, style: text.bodySmall!.copyWith(color: AppColors.muted)),
      };
      if (number != null && number.isNotEmpty) {
        phone = Row(
          children: [
            Expanded(child: phone),
            IconButton.filledTonal(
              tooltip: l10n.callPerson(name),
              onPressed: () => openDialer(context, number),
              icon: const Icon(Icons.call),
            ),
          ],
        );
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: AppColors.mint,
          child: Icon(
            otherIsDonor ? Icons.volunteer_activism_outlined : Icons.person_outline,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                otherIsDonor ? l10n.roleDonor : l10n.roleReceiver,
                style: text.labelMedium!.copyWith(color: AppColors.muted),
              ),
              // Tap the name for their public profile (with the donor's rating).
              InkWell(
                onTap: () => context.push(AppRoutes.user(r.otherId(myUid))),
                child: otherIsDonor
                    ? DonorRatingLine(donorId: r.donorId, donorName: name, style: text.titleSmall)
                    : Text(name, style: text.titleSmall),
              ),
              const SizedBox(height: 4),
              phone,
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${label.trim()}: ',
                    style: text.bodySmall!.copyWith(color: AppColors.muted),
                  ),
                  TextSpan(text: value, style: text.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
