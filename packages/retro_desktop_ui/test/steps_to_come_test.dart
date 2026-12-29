// The steps still to come are seen where their grey can hardly be told from what they stand on: in the example's One-bit,
// which has two colours, in a list box in dark mode, and on Paper's desk. Of four steps two showed.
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
  'a card': (_) => const RetroDesktopCard(child: _steps),
  'a well': (_) => const RetroDesktopWell(child: _steps),
  'a lit row in a well': (theme) => RetroDesktopWell(
    child: ColoredBox(
      color: theme.colors.highlight,
      child: RetroDesktopTheme(data: theme.onHighlight, child: _steps),
    ),
  ),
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

  testWidgets("the edge is a list box's own line, not the bright one", (
    tester,
  ) async {
    final theme = RetroDesktopThemeData.classic(Brightness.dark);
    await tester.pumpWidget(
      RetroDesktopApp(
        debugShowCheckedModeBanner: false,
        darkTheme: theme,
        brightness: Brightness.dark,
        home: const Center(child: RetroDesktopWell(child: _steps)),
      ),
    );
    final step = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(RetroDesktopStepProgress),
            matching: find.byType(DecoratedBox),
          )
          .last,
    );
    final shape = (step.decoration as ShapeDecoration).shape as OutlinedBorder;
    expect(shape.side.color, theme.colors.control);
  });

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

      // Dark mode's greys are nearly one in a list box; everywhere else the fill is seen.
      final faint = brightness == Brightness.dark && ground == 'a well';
      testWidgets(
        'in greys ${faint ? 'they have an edge' : 'they stay plain'} on $ground, ${brightness.name}',
        (tester) async {
          await show(tester, RetroDesktopThemeData.classic(brightness));
          expect(
            [for (var i = 0; i < 4; i++) await _hasEdge(tester, i)],
            [false, false, faint, faint],
          );
        },
      );

      // Paper's desk in light mode is nearly the steps' own grey, and on its highlight they are the highlight's colour.
      final pale =
          ground.contains('lit') ||
          ground.contains('highlight') ||
          brightness == Brightness.light && ground == 'the desk';
      testWidgets(
        'on Paper ${pale ? 'they have an edge' : 'they stay plain'} on $ground, ${brightness.name}',
        (tester) async {
          await show(tester, presetTheme(paper, brightness));
          expect(
            [for (var i = 0; i < 4; i++) await _hasEdge(tester, i)],
            [false, false, pale, pale],
          );
        },
      );
    }
  }
}
