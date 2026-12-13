import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/l10n/locale_controller.dart';

/// EN / عربي switch. The choice is saved, so the app reopens in the same language.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The language on screen right now (saved choice, or the phone's language).
    final current = Localizations.localeOf(context).languageCode;

    return Tooltip(
      message: context.l10n.languageSwitchTooltip,
      child: SegmentedButton<String>(
        showSelectedIcon: false,
        segments: const [
          // Each label is written in its own language, so both always read correctly.
          ButtonSegment(value: 'en', label: Text('EN')),
          ButtonSegment(value: 'ar', label: Text('عربي')),
        ],
        selected: {current},
        onSelectionChanged: (selection) {
          ref.read(localeControllerProvider.notifier).setLocale(Locale(selection.first));
        },
      ),
    );
  }
}
