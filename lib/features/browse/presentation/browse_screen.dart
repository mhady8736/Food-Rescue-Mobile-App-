import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/coming_soon.dart';

/// Receiver tab "Browse food" (built in a next step).
class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.browseFood)),
      body: const ComingSoon(icon: Icons.travel_explore_outlined),
    );
  }
}
