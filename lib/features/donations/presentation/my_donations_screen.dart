import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Donor tab "My donations" (built in a next step).
class MyDonationsScreen extends StatelessWidget {
  const MyDonationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.myDonationsTitle)),
      body: const ComingSoon(icon: Icons.inventory_2_outlined),
    );
  }
}
