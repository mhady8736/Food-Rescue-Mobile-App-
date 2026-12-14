// Draws the app icon and splash images from the same leaf logo as BrandMark.
// Run:  flutter test tool/branding/make_branding_test.dart
// Then: dart run flutter_launcher_icons  and  dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const primary = Color(0xFF012D1D);
const mint = Color(0xFFC6F0DA);
const leaf = IconData(0xf005, fontFamily: 'MaterialIcons'); // Icons.eco_outlined

Future<void> save(WidgetTester tester, Widget art, double size, String path) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox.square(dimension: size, child: art),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Widget leafIcon(double size) => Icon(leaf, size: size, color: mint);

void main() {
  testWidgets('branding images', (tester) async {
    final fontPath =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf';
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(File(fontPath).readAsBytesSync().buffer.asByteData()));
    await loader.load();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1200);
    addTearDown(tester.view.reset);
    Directory('assets/branding').createSync(recursive: true);

    // Legacy launcher icon: the full logo tile (Android rounds or masks it).
    await save(
      tester,
      Container(
        color: primary,
        child: Center(child: leafIcon(600)),
      ),
      1024,
      'assets/branding/icon.png',
    );
    // Adaptive icon foreground: the leaf inside the 66% safe zone, on transparent.
    await save(tester, Center(child: leafIcon(520)), 1024, 'assets/branding/icon_foreground.png');
    // Splash: the logo tile with rounded corners, like BrandMark.
    await save(
      tester,
      Center(
        child: Container(
          width: 600,
          height: 600,
          decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(180)),
          child: Center(child: leafIcon(330)),
        ),
      ),
      1024,
      'assets/branding/splash_logo.png',
    );
  });
}
