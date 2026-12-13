import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_widgets.dart';

/// Shown instead of the app when an admin suspended the account. The security rules
/// block every write from it anyway (isActive()); this page just explains why.
class SuspendedScreen extends ConsumerWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AuthScaffold(
      showBack: false,
      children: [
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: Color(0x1493000A), shape: BoxShape.circle),
            child: const Icon(Icons.block, size: 40, color: AppColors.danger),
          ),
        ),
        const SizedBox(height: 24),
        AuthHeader(title: l10n.suspendedTitle, subtitle: l10n.suspendedText),
        OutlinedButton(
          onPressed: () => ref.read(authRepositoryProvider).logOut(),
          child: Text(l10n.logOut),
        ),
      ],
    );
  }
}
