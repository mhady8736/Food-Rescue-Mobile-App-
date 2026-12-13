import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/firebase/firebase_health.dart';
import 'status_badge.dart';

/// Debug builds only: shows where Firebase calls go and whether the server answers.
/// Developer info, so it is not translated. Release builds show nothing.
class FirebaseStatusBadge extends ConsumerWidget {
  const FirebaseStatusBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();

    final target = FirebaseEnv.useEmulators ? 'emulators @ ${FirebaseEnv.emulatorHost}' : 'live project';
    final reachable = ref.watch(firestoreReachableProvider);

    return reachable.when(
      loading: () => StatusBadge(label: 'Firebase: $target …', tone: BadgeTone.warning),
      error: (_, _) => StatusBadge(label: 'Firebase: $target ✗', tone: BadgeTone.danger),
      data: (ok) => StatusBadge(
        label: 'Firebase: $target ${ok ? '✓' : '✗ not reachable'}',
        tone: ok ? BadgeTone.success : BadgeTone.danger,
      ),
    );
  }
}
