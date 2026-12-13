import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/coming_soon.dart';

/// "Add a donation" form (built in a next step). Opened full screen from Home.
class AddDonationScreen extends StatelessWidget {
  const AddDonationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.addDonation)),
      body: const ComingSoon(icon: Icons.add_circle_outline),
    );
  }
}
