import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/osm_map.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../application/donation_providers.dart';
import '../domain/donation.dart';
import 'donation_labels.dart';
import 'widgets/delete_donation.dart';
import 'widgets/donation_card.dart';

/// Google Maps directions to a point (opens the Maps app, or the browser).
Uri directionsUri(double lat, double lng) =>
    Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');

/// One donation: photo, all details, donor and rating, map, directions, and the
/// owner's edit/delete (or the receiver's reserve button).
class DonationDetailsScreen extends ConsumerWidget {
  const DonationDetailsScreen({super.key, required this.donationId});

  final String donationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final donation = ref.watch(donationProvider(donationId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.donationDetailsTitle)),
      body: switch (donation) {
        AsyncData(:final value?) => _Details(donation: value),
        AsyncData() => Padding(
          padding: const EdgeInsets.all(20),
          child: FormMessage(l10n.errorDonationNotFound, tone: FormMessageTone.info),
        ),
        AsyncError(:final error) => Padding(
          padding: const EdgeInsets.all(20),
          child: FormMessage(friendlyError(l10n, error)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.donation});

  final Donation donation;

  Future<void> _directions(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.mapsOpenFailed;
    final uri = directionsUri(donation.location.lat, donation.location.lng);
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final status = donation.statusAt(now);
    final me = ref.watch(sessionProvider).user;
    final isOwner = me?.uid == donation.donorId;
    final donor = ref.watch(userDocProvider(donation.donorId)).value;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AspectRatio(aspectRatio: 16 / 10, child: DonationImage(donation: donation, iconSize: 64)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.foodType(donation.foodType),
                      style: text.headlineSmall!.copyWith(color: AppColors.primary),
                    ),
                  ),
                  StatusBadge(label: l10n.status(status), tone: toneFor(status)),
                ],
              ),
              const SizedBox(height: 4),
              Text(l10n.quantity(donation.quantity, donation.unit), style: text.titleMedium),
              if (status == DonationStatus.available) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.expiresIn(donation.expiryTime, now),
                  style: text.bodyMedium!.copyWith(color: AppColors.accentInk, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 16),

              // Donor and rating
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.mint,
                    child: Icon(Icons.volunteer_activism_outlined, color: AppColors.primary),
                  ),
                  title: Text(donation.donorName, style: text.titleSmall),
                  subtitle: Text('${l10n.donatedBy} · ${_rating(l10n, donor)}'),
                ),
              ),
              const SizedBox(height: 16),

              Text(l10n.aboutTitle, style: text.titleMedium),
              const SizedBox(height: 6),
              Text(donation.description, style: text.bodyLarge),
              const SizedBox(height: 16),

              _InfoRow(Icons.schedule, l10n.pickupWindow, l10n.pickupRange(donation.pickupStart, donation.pickupEnd)),
              _InfoRow(Icons.hourglass_bottom, l10n.expiresLabel, l10n.dateTime(donation.expiryTime)),
              _InfoRow(Icons.place_outlined, l10n.addressLabel, donation.address),
              if (donation.notes != null && donation.notes!.isNotEmpty)
                _InfoRow(Icons.sticky_note_2_outlined, l10n.notesTitle, donation.notes!),
              if (donation.createdAt != null)
                _InfoRow(Icons.event_available_outlined, l10n.postedLabel, l10n.dateTime(donation.createdAt!)),
              const SizedBox(height: 12),

              Text(l10n.locationTitle, style: text.titleMedium),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  height: 200,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: donation.location.latLng,
                      initialZoom: 15,
                      maxZoom: osmMaxZoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag | InteractiveFlag.doubleTapZoom,
                      ),
                    ),
                    children: [
                      osmTileLayer(),
                      MarkerLayer(markers: [pinMarker(donation.location)]),
                      const OsmAttribution(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _directions(context),
                icon: const Icon(Icons.directions_outlined),
                label: Text(l10n.getDirections),
              ),
              const SizedBox(height: 20),

              if (isOwner)
                _OwnerActions(donation: donation, now: now)
              else if (me?.role == UserRole.receiver) ...[
                FilledButton.icon(
                  style: AppButtonStyles.accent,
                  // Reservations are the next step.
                  onPressed: null,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(l10n.reserveNow),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.reserveComingSoon,
                  textAlign: TextAlign.center,
                  style: text.bodySmall!.copyWith(color: AppColors.muted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _rating(AppLocalizations l10n, AppUser? donor) {
    if (donor == null || donor.ratingCount == 0) return l10n.noReviews;
    final average = donor.ratingTotal / donor.ratingCount;
    return l10n.reviewsSummary(donor.ratingCount, average.toStringAsFixed(1));
  }
}

class _OwnerActions extends ConsumerWidget {
  const _OwnerActions({required this.donation, required this.now});

  final Donation donation;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canEdit = donation.canEditAt(now);
    final canDelete = donation.canDeleteAt(now);

    if (!canEdit && !canDelete) {
      return FormMessage(l10n.reservedCantChange, tone: FormMessageTone.info);
    }
    return Row(
      children: [
        if (canEdit)
          Expanded(
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.editDonation(donation.id)),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.edit),
            ),
          ),
        if (canEdit && canDelete) const SizedBox(width: 12),
        if (canDelete)
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: () async {
                final deleted = await confirmAndDeleteDonation(context, ref, donation);
                if (deleted && context.mounted) {
                  context.canPop() ? context.pop() : context.go(AppRoutes.myDonations);
                }
              },
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.trim(), style: text.labelMedium!.copyWith(color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(value, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
