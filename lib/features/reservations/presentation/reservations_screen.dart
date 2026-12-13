import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Reservations tab, for donors and receivers (built in a next step).
class ReservationsScreen extends StatelessWidget {
  const ReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reservationsTitle)),
      body: const ComingSoon(icon: Icons.event_note_outlined),
    );
  }
}
