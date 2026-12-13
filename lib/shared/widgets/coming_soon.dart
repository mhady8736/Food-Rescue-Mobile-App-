import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';

/// Body for pages that are not built yet: a clear "coming in the next step" message
/// and a button back to Home, so no tap ever leads nowhere.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.icon, this.showHomeButton = true});

  final IconData icon;
  final bool showHomeButton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(l10n.comingSoonTitle, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              l10n.comingSoonText,
              style: text.bodyMedium!.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
            if (showHomeButton) ...[
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: Text(l10n.backToHome),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
