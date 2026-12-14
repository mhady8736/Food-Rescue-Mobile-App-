import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../admin/presentation/admin_overview_screen.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import 'donor_dashboard.dart';
import 'receiver_dashboard.dart';

/// Home tab: each role has its own dashboard (website: /dashboard).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider.select((s) => s.user?.role));
    return switch (role) {
      UserRole.donor => const DonorDashboardView(),
      UserRole.receiver => const ReceiverDashboardView(),
      UserRole.admin => const AdminOverviewScreen(),
      null => const SizedBox.shrink(),
    };
  }
}
