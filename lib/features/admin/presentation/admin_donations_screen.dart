import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_message.dart';
import '../../donations/application/donation_providers.dart';
import '../../donations/domain/donation.dart';
import '../../donations/presentation/donation_labels.dart';
import '../../donations/presentation/widgets/donation_card.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Admin donations list (website: /admin/donations): every donation with its status;
/// an inappropriate one can be removed (the donor, and a receiver who reserved it, are told).
class AdminDonationsScreen extends ConsumerStatefulWidget {
  const AdminDonationsScreen({super.key});

  @override
  ConsumerState<AdminDonationsScreen> createState() => _AdminDonationsScreenState();
}

class _AdminDonationsScreenState extends ConsumerState<AdminDonationsScreen> {
  final _search = TextEditingController();
  DonationStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final donations = ref.watch(adminDonationsProvider);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminDonationsTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchPlaceholder),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                for (final s in [null, ...DonationStatus.values])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(s == null ? l10n.allStatuses : l10n.status(s)),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (donations) {
              AsyncValue(:final value?) => _list(
                filterDonations(value, now: now, search: _search.text, status: _status, foodTypeLabel: l10n.foodType),
                now,
              ),
              AsyncValue(:final error?) => Padding(
                padding: const EdgeInsets.all(16),
                child: FormMessage(friendlyError(l10n, error)),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }

  Widget _list(List<Donation> items, DateTime now) {
    final l10n = context.l10n;
    if (items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [EmptyState(icon: Icons.inventory_2_outlined, title: l10n.noDonationsFound)],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text(
            l10n.donationsShown(items.length),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.muted),
          );
        }
        final d = items[i - 1];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DonationCard(donation: d, now: now, showStatus: true, onTap: () => context.push(AppRoutes.donation(d.id))),
            if (d.status != DonationStatus.removed)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: RemoveDonationButton(donation: d),
              ),
          ],
        );
      },
    );
  }
}

/// "Remove" with a confirmation: one transaction that hides the donation, cancels its
/// reservation and tells the people involved.
class RemoveDonationButton extends ConsumerStatefulWidget {
  const RemoveDonationButton({super.key, required this.donation});

  final Donation donation;

  @override
  ConsumerState<RemoveDonationButton> createState() => _RemoveDonationButtonState();
}

class _RemoveDonationButtonState extends ConsumerState<RemoveDonationButton> {
  bool _busy = false;

  Future<void> _remove() async {
    final l10n = context.l10n;
    final d = widget.donation;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.remove_circle_outline, color: AppColors.danger),
        title: Text(l10n.removeDonationTitle),
        content: Text(
          d.activeReservationId == null
              ? l10n.removeDonationText(d.donorName)
              : '${l10n.removeDonationText(d.donorName)}\n\n${l10n.removeDonationReserved}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.keepIt)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.removeAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(adminRepositoryProvider).removeDonation(d.id);
      ref
        ..invalidate(adminCountersProvider)
        ..invalidate(availableDonationsProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.donationRemovedToast)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
      onPressed: _busy ? null : _remove,
      icon: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.remove_circle_outline),
      label: Text(l10n.removeAction),
    );
  }
}
