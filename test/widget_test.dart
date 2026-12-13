import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/app.dart';
import 'package:food_rescue/core/firebase/firebase_health.dart';
import 'package:food_rescue/core/storage/shared_preferences_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app with fake phone storage holding [saved] values.
Future<void> pumpApp(WidgetTester tester, {Map<String, Object> saved = const {}}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        // Tests run without Firebase: pretend the server answered.
        firestoreReachableProvider.overrideWith((ref) async => true),
      ],
      child: const FoodRescueApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts in English, left to right', (tester) async {
    await pumpApp(tester);

    expect(find.text('Food Rescue'), findsOneWidget);
    expect(find.text('Rescue food. Feed people.'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Food Rescue'))), TextDirection.ltr);
  });

  testWidgets('switching to Arabic flips to right to left and is saved', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();

    expect(find.text('إنقاذ الطعام'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('إنقاذ الطعام'))), TextDirection.rtl);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_locale'), 'ar');
  });

  testWidgets('opens in the saved language', (tester) async {
    await pumpApp(tester, saved: {'app_locale': 'ar'});

    expect(find.text('أنقذ الطعام. أطعم الناس.'), findsOneWidget);
  });
}
