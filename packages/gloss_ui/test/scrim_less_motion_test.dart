// With less motion the page behind a dialog or a sheet darkens and lightens with
// it, in one short fade. The scrim ran on a time of its own, over 300 ms: it came
// after the panel, and as the panel closed the page stayed dark and was then
// bright at once.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

/// How bright the page is in its corner, away from the panel.
Future<double> _corner(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final pixels = (await tester.runAsync<ByteData>(() async {
    final image = await layer.toImage(const Rect.fromLTWH(4, 4, 2, 2));
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
  return pixels.getUint8(1) / 255;
}

void main() {
  for (final (setting, features) in [
    (
      "an iPhone's setting",
      const FakeAccessibilityFeatures(reduceMotion: true),
    ),
    (
      "Android's and the web's",
      const FakeAccessibilityFeatures(disableAnimations: true),
    ),
  ]) {
    for (final kind in ['dialog', 'sheet']) {
      testWidgets('a $kind and its scrim, with $setting', (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        late BuildContext page;
        await tester.pumpWidget(
          GlossApp(
            debugShowCheckedModeBanner: false,
            home: Builder(
              builder: (context) {
                page = context;
                return const GlossScreen(
                  scroll: false,
                  body: SizedBox.expand(),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bright = await _corner(tester);

        // How dark the page is, from 0 to 1, a frame after another.
        Future<List<double>> frames(double dark) async {
          final shares = <double>[];
          await tester.pump();
          for (var i = 0; i < 24; i++) {
            shares.add((bright - await _corner(tester)) / (bright - dark));
            await tester.pump(const Duration(milliseconds: 16));
          }
          return shares;
        }

        void open() => kind == 'dialog'
            ? showGlossDialog<void>(
                context: page,
                builder: (_) => const GlossDialog(title: Text('Delete?')),
              )
            : showGlossSheet<void>(
                context: page,
                builder: (_) => const Text('Vegetarian'),
              );

        open();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        final dark = await _corner(tester);
        expect(bright - dark, greaterThan(.1));
        Navigator.of(page, rootNavigator: true).pop();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));

        // 160 ms: a short fade and the frame it starts in.
        open();
        final coming = await frames(dark);
        expect(coming[10], greaterThan(.9), reason: 'coming: $coming');
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));

        Navigator.of(page, rootNavigator: true).pop();
        final going = await frames(dark);
        expect(going[10], lessThan(.1), reason: 'going: $going');
        for (var i = 1; i < going.length; i++) {
          expect(
            going[i - 1] - going[i],
            lessThan(.6),
            reason: 'never all at once: $going',
          );
        }
      });
    }
  }
}
