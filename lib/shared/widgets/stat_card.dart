import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'app_card.dart';

/// One number on a dashboard: an icon, the number and what it counts.
/// [highlight] draws attention (amber) when something needs action.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.note,
    this.highlight = false,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// Usually a number. A widget, so the rating can show stars.
  final Widget value;
  final String? note;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final body = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: highlight ? AppColors.accentSoft : AppColors.mint,
            child: Icon(icon, size: 20, color: highlight ? AppColors.accentInk : AppColors.primary),
          ),
          const SizedBox(height: 10),
          DefaultTextStyle(
            style: text.headlineSmall!.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
            child: value,
          ),
          const SizedBox(height: 2),
          Text(label, style: text.bodySmall!.copyWith(color: AppColors.muted)),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(
              note!,
              style: text.labelSmall!.copyWith(
                color: highlight ? AppColors.accentInk : AppColors.subtle,
                fontWeight: highlight ? FontWeight.w700 : null,
              ),
            ),
          ],
        ],
      ),
    );
    return AppCard(
      padding: EdgeInsets.zero,
      child: Semantics(
        button: onTap != null,
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      ),
    );
  }
}

/// Two stat cards per row, all the same height. An odd last card takes the whole row.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              if (i + 1 < children.length) ...[const SizedBox(width: 12), Expanded(child: children[i + 1])],
            ],
          ),
        ),
      );
      if (i + 2 < children.length) rows.add(const SizedBox(height: 12));
    }
    return Column(children: rows);
  }
}
