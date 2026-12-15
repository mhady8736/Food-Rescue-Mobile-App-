import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/skeleton.dart';
import '../application/donation_providers.dart';
import '../domain/donation.dart';
import 'widgets/delete_donation.dart';
import 'widgets/donation_card.dart';

/// Donor tab "My donations": every donation they posted, newest first, with a
/// status badge. Edit while available; delete unless reserved.
class MyDonationsScreen extends ConsumerWidget {
  const MyDonationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final donations = ref.watch(myDonationsProvider);

    // The list is live already; pull to refresh restarts the listener anyway
    // (useful after a network problem).
    Future<void> refresh() async {
      ref.invalidate(myDonationsProvider);
      await ref.read(myDonationsProvider.future).catchError((_) => const <Donation>[]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myDonationsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addDonation),
        icon: const Icon(Icons.add),
        label: Text(l10n.addDonation),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: switch (donations) {
          AsyncData(:final value) when value.isEmpty => _Empty(),
          AsyncData(:final value) => _List(donations: value),
          AsyncError(:final error) => ListView(
            padding: const EdgeInsets.all(20),
            children: [FormMessage(friendlyError(l10n, error))],
          ),
          _ => const SkeletonList(),
        },
      ),
    );
  }
}

/// The donor's donations, with their status.
class _List extends ConsumerWidget {
  const _List({required this.donations});

  final List<Donation> donations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: donations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final d = donations[i];
        final canEdit = d.canEditAt(now);
        final canDelete = d.canDeleteAt(now);
        return DonationCard(
          donation: d,
          now: now,
          showStatus: true,
          onTap: () => context.push(AppRoutes.donation(d.id)),
          trailing: (canEdit || canDelete)
              ? PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  padding: EdgeInsets.zero,
                  onSelected: (action) => action == 'edit'
                      ? context.push(AppRoutes.editDonation(d.id))
                      : confirmAndDeleteDonation(context, ref, d),
                  itemBuilder: (_) => [
                    if (canEdit)
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l10n.edit)),
                      ),
                    if (canDelete)
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                          title: Text(l10n.delete, style: const TextStyle(color: AppColors.danger)),
                        ),
                      ),
                  ],
                )
              : null,
        );
      },
    );
  }
}

/// For a new donor. It is a list, so pull to refresh still works.
class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
            child: const Icon(Icons.inventory_2_outlined, size: 40, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.myDonationsEmptyTitle, style: text.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          l10n.myDonationsEmptyText,
          style: text.bodyMedium!.copyWith(color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Center(
          child: FilledButton.icon(
            style: AppButtonStyles.accent,
            onPressed: () => context.push(AppRoutes.addDonation),
            icon: const Icon(Icons.add),
            label: Text(l10n.postFirst),
          ),
        ),
      ],
    );
  }
}
