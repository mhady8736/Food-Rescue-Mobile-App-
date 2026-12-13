import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';

/// Home tab: a greeting and the main actions for the person's role.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(sessionProvider).user;
    if (user == null) return const SizedBox.shrink();

    final (intro, actions) = switch (user.role) {
      UserRole.donor => (
        l10n.homeDonorText,
        [
          _Action(Icons.add_circle_outline, l10n.addDonation, AppRoutes.addDonation, push: true),
          _Action(Icons.inventory_2_outlined, l10n.myDonationsTitle, AppRoutes.myDonations),
          _Action(Icons.event_note_outlined, l10n.reservationsTitle, AppRoutes.reservations),
        ],
      ),
      UserRole.receiver => (
        l10n.homeReceiverText,
        [
          _Action(Icons.travel_explore_outlined, l10n.browseFood, AppRoutes.browse),
          _Action(Icons.event_note_outlined, l10n.reservationsTitle, AppRoutes.reservations),
        ],
      ),
      UserRole.admin => (
        l10n.homeAdminText,
        [_Action(Icons.travel_explore_outlined, l10n.browseFood, AppRoutes.browse)],
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const BrandMark(size: 32)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(l10n.homeHello(user.name), style: text.headlineMedium!.copyWith(color: AppColors.primary)),
          const SizedBox(height: 6),
          Text(intro, style: text.bodyLarge!.copyWith(color: AppColors.muted)),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: AppButtonStyles.accent,
            icon: Icon(actions.first.icon),
            label: Text(actions.first.label),
            onPressed: () => actions.first.open(context),
          ),
          const SizedBox(height: 20),
          for (final action in actions.skip(1)) ...[
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Icon(action.icon, color: AppColors.primary),
                ),
                title: Text(action.label, style: text.titleMedium),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => action.open(context),
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          Text(l10n.howTitle, style: text.titleLarge),
          const SizedBox(height: 8),
          for (final (n, title, body) in [
            (1, l10n.step1Title, l10n.step1Text),
            (2, l10n.step2Title, l10n.step2Text),
            (3, l10n.step3Title, l10n.step3Text),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.accentSoft,
                child: Text('$n', style: text.labelLarge!.copyWith(color: AppColors.accentInk)),
              ),
              title: Text(title, style: text.titleSmall),
              subtitle: Text(body),
            ),
        ],
      ),
    );
  }
}

class _Action {
  const _Action(this.icon, this.label, this.path, {this.push = false});

  final IconData icon;
  final String label;
  final String path;

  /// Full-screen pages are pushed (with a back arrow); tabs are switched to.
  final bool push;

  void open(BuildContext context) => push ? context.push(path) : context.go(path);
}
