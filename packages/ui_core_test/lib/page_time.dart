/// Tests a design system runs on its page route: with less motion a page is
/// there, and gone, within 100 ms.
///
/// ```dart
/// testPageTime(
///   app: PlannerApp.new,
///   route: (builder) => PlannerPageRoute<void>(builder: builder),
/// );
/// ```
library;

import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a page of the design system comes and goes in a short fade, in
/// its place, for a reader who asks for less motion.
///
/// [app] is the constructor of the design system's app, [route] makes its page
/// route.
///
/// The setting is an iPhone's, which Flutter tells apart from the others and
/// which leaves every time as it is; under Android's and the web's, Flutter
/// itself shortens what a controller runs. The page is watched as a picture, on
/// an iPhone and on Android: 100 ms after it was pushed, and after it was
/// popped, nothing on the screen changes any more. A design system's
/// `PageRoute` has it by `RawPageRouteTimes` of ui_core.
void testPageTime({
  required Widget Function({
    GlobalKey<NavigatorState>? navigatorKey,
    TransitionBuilder? builder,
    Widget? home,
  })
  app,
  required Route<void> Function(WidgetBuilder builder) route,
}) {
  Widget paper(Color ground, Color sheet) => ColoredBox(
    color: ground,
    child: Center(
      child: SizedBox(width: 200, height: 300, child: ColoredBox(color: sheet)),
    ),
  );

  testWidgets(
    'with less motion a page is there, and gone, within 100 ms',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final screen = GlobalKey(), navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        RepaintBoundary(
          key: screen,
          child: app(
            navigatorKey: navigator,
            home: paper(const Color(0xFFFFFFFF), const Color(0xFF204080)),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      // The picture on the screen, half as large: at that size every edge of
      // the screen falls between two pixels, so the page under a new one can't
      // show through the last of them.
      Future<Uint8List> picture() async => (await tester.runAsync(() async {
        final box =
            screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 0.5);
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;

      Future<void> stands(String what) async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        // What is at its end now is seen in the next frame.
        await tester.pump(const Duration(milliseconds: 10));
        final soon = await picture();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
        final late = await picture();
        var changed = 0;
        for (var i = 0; i < late.length; i += 4) {
          for (var channel = 0; channel < 3; channel++) {
            if ((late[i + channel] - soon[i + channel]).abs() > 2) {
              changed++;
              break;
            }
          }
        }
        expect(
          changed / (late.length / 4),
          0,
          reason:
              'The page is still $what after 100 ms: this share of the screen '
              'changes later.',
        );
      }

      navigator.currentState!
          .push(
            route(
              (_) => paper(const Color(0xFFFFE0B0), const Color(0xFF903020)),
            ),
          )
          .ignore();
      await stands('coming');
      navigator.currentState!.pop();
      await stands('going');
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );
}
