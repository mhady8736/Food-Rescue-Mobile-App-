import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';
import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// The root widget: connects the theme, the language and the navigation.
class FoodRescueApp extends ConsumerWidget {
  const FoodRescueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // null = no choice saved yet, so follow the phone's language.
    final locale = ref.watch(localeControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,

      // Language. GlobalMaterialLocalizations (inside localizationsDelegates) also
      // turns the whole app right-to-left when the language is Arabic.
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: resolveAppLocale,

      theme: AppTheme.light(),
      // The fonts depend on the language, which is only known below MaterialApp.
      builder: (context, child) => Theme(
        data: AppTheme.light(arabic: context.isArabic),
        child: child!,
      ),
    );
  }
}
