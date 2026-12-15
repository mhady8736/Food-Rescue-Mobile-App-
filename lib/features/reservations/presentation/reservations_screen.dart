import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../application/reservation_providers.dart';
import '../domain/reservation.dart';
import 'widgets/reservation_card.dart';

/// Reservations tab, for both roles: Active (pending, confirmed) and Past
/// (picked up, cancelled). Live: changes by the other side appear by themselves.
class ReservationsScreen extends ConsumerWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isDonor = ref.watch(sessionProvider.select((s) => s.user?.role)) == UserRole.donor;
    final all = ref.watch(myReservationsProvider);

    Widget tab({required bool active}) => switch (all) {
      AsyncData(:final value) => _List(
        items: [
          for (final r in value)
            if (r.status.isActive == active) r,
        ],
        active: active,
        isDonor: isDonor,
      ),
      AsyncError(:final error) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FormMessage(friendlyError(l10n, error)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => ref.invalidate(myReservationsProvider), child: Text(l10n.retry)),
        ],
      ),
      _ => const SkeletonList(cardHeight: 150),
    };

    final activeCount = all.value?.where((r) => r.status.isActive).length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reservationsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: activeCount == null || activeCount == 0 ? l10n.tabActive : '${l10n.tabActive} ($activeCount)'),
              Tab(text: l10n.tabPast),
            ],
          ),
        ),
        body: TabBarView(children: [tab(active: true), tab(active: false)]),
      ),
    );
  }
}

/// One tab: active or past reservations.
class _List extends ConsumerWidget {
  const _List({required this.items, required this.active, required this.isDonor});

  final List<Reservation> items;
  final bool active;
  final bool isDonor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    // The list is live already; pulling restarts the stream (e.g. after a lost connection).
    Future<void> refresh() async {
      ref.invalidate(myReservationsProvider);
      await ref.read(myReservationsProvider.future).catchError((_) => <Reservation>[]);
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
          children: [
            const Icon(Icons.event_note_outlined, size: 56, color: AppColors.secondary),
            const SizedBox(height: 16),
            Text(
              active ? l10n.emptyActiveTitle : l10n.emptyPastTitle,
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              active ? (isDonor ? l10n.emptyActiveDonor : l10n.emptyActiveReceiver) : l10n.emptyPastText,
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: AppColors.muted),
            ),
            if (active && !isDonor) ...[
              const SizedBox(height: 20),
              Center(
                child: FilledButton.icon(
                  onPressed: () => context.go(AppRoutes.browse),
                  icon: const Icon(Icons.travel_explore),
                  label: Text(l10n.browseFood),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Text(
              isDonor ? l10n.reservationsDonorIntro : l10n.reservationsReceiverIntro,
              style: text.bodySmall!.copyWith(color: AppColors.muted),
            );
          }
          final r = items[i - 1];
          return ReservationCard(
            key: ValueKey(r.id),
            reservation: r,
            onTap: () => context.push(AppRoutes.reservation(r.id)),
          );
        },
      ),
    );
  }
}
