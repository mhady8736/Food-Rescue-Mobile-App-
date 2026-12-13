import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Notifications tab: in-app notifications (built in a next step).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notificationsTitle)),
      body: const ComingSoon(icon: Icons.notifications_none_outlined),
    );
  }
}
