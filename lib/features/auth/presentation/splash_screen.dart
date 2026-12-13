import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../application/session.dart';

/// First screen: shows the logo while we check whether someone is logged in.
/// The router moves on by itself as soon as the answer arrives.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final l10n = context.l10n;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(size: 72, showName: false),
              const SizedBox(height: 16),
              Text(
                l10n.appName,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 32),
              if (session.stage == SessionStage.error) ...[
                Text(l10n.splashError, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(authUserProvider);
                    final uid = session.authUser?.uid;
                    if (uid != null) ref.invalidate(userDocProvider(uid));
                  },
                  child: Text(l10n.retry),
                ),
              ] else
                const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
