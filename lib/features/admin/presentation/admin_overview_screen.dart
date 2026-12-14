import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/form_message.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../home/presentation/widgets/dashboard_parts.dart';
import '../../profile/presentation/profile_labels.dart';
import '../../reservations/presentation/reservation_labels.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';

/// Admin home (website: /admin): how many users, donations and reservations, by kind.
class AdminOverviewScreen extends ConsumerWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final counters = ref.watch(adminCountersProvider);
    final claim = ref.watch(isAdminProvider);

    Future<void> refresh() async {
      ref.invalidate(adminCountersProvider);
      ref.invalidate(isAdminProvider);
      await ref
          .read(adminCountersProvider.future)
          .catchError((_) => const AdminCounters(users: {}, donations: {}, reservations: {}));
    }

    return DashboardScaffold(
      intro: l10n.homeAdminText,
      onRefresh: refresh,
      children: [
        // The role says admin but the token has no claim yet: the rules will refuse.
        if (claim.value == false) ...[
          FormMessage(l10n.adminClaimMissing, tone: FormMessageTone.info),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.group_outlined),
                label: Text(l10n.adminUsersTitle),
                onPressed: () => context.go(AppRoutes.adminUsers),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(l10n.adminDonationsTitle),
                onPressed: () => context.go(AppRoutes.adminDonations),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        switch (counters) {
          AsyncValue(:final value?) => Column(
            children: [
              _CounterCard(
                icon: Icons.group_outlined,
                title: l10n.adminUsersTitle,
                total: value.totalUsers,
                rows: [for (final e in value.users.entries) (l10n.roleName(e.key), e.value)],
              ),
              _CounterCard(
                icon: Icons.inventory_2_outlined,
                title: l10n.adminDonationsTitle,
                total: value.totalDonations,
                rows: [for (final e in value.donations.entries) (l10n.status(e.key), e.value)],
              ),
              _CounterCard(
                icon: Icons.event_note_outlined,
                title: l10n.reservationsTitle,
                total: value.totalReservations,
                rows: [for (final e in value.reservations.entries) (l10n.reservationStatus(e.key), e.value)],
              ),
            ],
          ),
          AsyncValue(:final error?) => Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FormMessage(friendlyError(l10n, error)),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
        const ImpactLinkCard(),
      ],
    );
  }
}

/// One group of counters: the total, then one line per kind.
class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.icon, required this.title, required this.total, required this.rows});

  final IconData icon;
  final String title;
  final int total;
  final List<(String, int)> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.secondary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: text.titleMedium)),
                Text('$total', style: text.headlineSmall!.copyWith(color: AppColors.primary)),
              ],
            ),
            const Divider(height: 20),
            for (final (label, n) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
                    ),
                    Text('$n', style: text.titleSmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
