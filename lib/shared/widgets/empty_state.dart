import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// "Nothing here yet", with what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.text, this.action});

  final IconData icon;
  final String title;
  final String? text;

  /// Usually a button with the clear next step.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Icon(icon, size: 36, color: AppColors.secondary),
            const SizedBox(height: 10),
            Text(title, style: style.titleMedium, textAlign: TextAlign.center),
            if (text != null) ...[
              const SizedBox(height: 6),
              Text(
                text!,
                style: style.bodyMedium!.copyWith(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}
