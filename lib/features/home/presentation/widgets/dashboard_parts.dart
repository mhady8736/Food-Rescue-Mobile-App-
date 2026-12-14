import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/brand_mark.dart';
import '../../../auth/application/session.dart';

/// The top of every dashboard: logo bar, "Hello, Mona" and one line about the role.
class DashboardScaffold extends ConsumerWidget {
  const DashboardScaffold({super.key, required this.intro, required this.onRefresh, required this.children});

  final String intro;
  final Future<void> Function() onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final name = ref.watch(sessionProvider.select((s) => s.user?.name)) ?? '';
    return Scaffold(
      appBar: AppBar(title: const BrandMark(size: 32)),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(l10n.homeHello(name), style: text.headlineMedium!.copyWith(color: AppColors.primary)),
            const SizedBox(height: 6),
            Text(intro, style: text.bodyLarge!.copyWith(color: AppColors.muted)),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// A section title with an optional link on the other side ("Manage").
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction, this.dot = false});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  /// A small amber dot: something here needs the person.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          if (dot) ...[
            const DecoratedBox(
              decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              child: SizedBox.square(dimension: 10),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Semantics(header: true, child: Text(title, style: text.titleLarge)),
          ),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
