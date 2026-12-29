// The steps still to come are seen in a palette whose shaded grey is the colour of what they stand on. The example's
// One-bit has two colours: of four steps two showed.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// ignore_for_file: avoid_relative_lib_imports — the presets are the example's; example/ is not a dependency of the package.
import '../example/lib/presets/presets.dart';
import 'support.dart';

const _steps = RetroDesktopStepProgress(
  count: 4,
  currentStep: 1,
  name: 'Set up',
);

final _grounds = <String, Widget Function(RetroDesktopThemeData theme)>{
  'the desk': (_) => _steps,
  'a window': (_) =>
      const RetroDesktopWindow(title: Text('Set up'), child: _steps),
  'a well': (_) => const RetroDesktopWell(child: _steps),
  'the highlight': (theme) => ColoredBox(
    color: theme.colors.highlight,
    child: RetroDesktopTheme(data: theme.onHighlight, child: _steps),
  ),
};

/// Whether step [index] has a line along its top that its middle hasn't.
Future<bool> _hasEdge(WidgetTester tester, int index) async {
  final step = tester.getRect(
    find
        .descendant(
          of: find.byType(RetroDesktopStepProgress),
          matching: find.byType(DecoratedBox),
        )
        .at(index),
  );
  final app = tester.element(find.byType(WidgetsApp).first);
  return (await tester.runAsync(() async {
    final image = await captureImage(app);
    final data = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final scale =
        image.width /
        tester.view.physicalSize.width *
        tester.view.devicePixelRatio;
    int at(double y) => data.getUint32(
      ((y * scale).floor() * image.width + (step.center.dx * scale).floor()) *
          4,
    );
    final edged = at(step.top + .5) != at(step.center.dy);
    image.dispose();
    return edged;
  }))!;
}

void main() {
  setUpAll(loadRetroDesktopFonts);

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: ground, value: build) in _grounds.entries) {
      Future<void> show(WidgetTester tester, RetroDesktopThemeData theme) =>
          tester.pumpWidget(
            RetroDesktopApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: Center(child: build(theme)),
            ),
          );

      testWidgets('in two colours, on $ground, ${brightness.name}', (
        tester,
      ) async {
        await show(tester, presetTheme(oneBit, brightness));
        expect(
          [for (var i = 0; i < 4; i++) await _hasEdge(tester, i)],
          [false, false, true, true],
        );
      });

      testWidgets('in greys they stay plain on $ground, ${brightness.name}', (
        tester,
      ) async {
        await show(tester, RetroDesktopThemeData.classic(brightness));
        expect([
          for (var i = 0; i < 4; i++) await _hasEdge(tester, i),
        ], everyElement(isFalse));
      });
    }
  }
}
