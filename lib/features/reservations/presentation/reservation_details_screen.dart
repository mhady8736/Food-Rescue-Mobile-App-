import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/form_message.dart';
import '../application/reservation_providers.dart';
import 'widgets/reservation_card.dart';

/// One reservation on its own page (opened from a notification or a list), with a link
/// to the donation.
class ReservationDetailsScreen extends ConsumerWidget {
  const ReservationDetailsScreen({super.key, required this.reservationId});

  final String reservationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reservation = ref.watch(reservationProvider(reservationId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reservationTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          switch (reservation) {
            AsyncData(:final value?) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReservationCard(reservation: value),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.donation(value.donationId)),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.donationDetailsTitle),
                ),
              ],
            ),
            AsyncData() => FormMessage(l10n.reservationNotFound, tone: FormMessageTone.info),
            // A reservation that isn't mine is refused by the rules: same message.
            AsyncError(:final error) => FormMessage(
              isPermissionDenied(error) ? l10n.reservationNotFound : friendlyError(l10n, error),
              tone: FormMessageTone.info,
            ),
            _ => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}
