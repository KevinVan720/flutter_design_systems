// With the chiselled bevel, an empty checkbox or radio on white paper is closed
// all round. Its light edge is white, and on the white of a list box or a well
// only the upper left half of the box was seen, like a corner mark. On the
// machine's grey the edge stays white.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

const _white = Color(0xFFFFFFFF);

void main() {
  /// The colours met going out of [mark]'s middle for 14 px: down, and to the
  /// right.
  Future<(List<Color> down, List<Color> right)> edges(
    WidgetTester tester,
    Widget child,
    Finder mark, {
    Brightness brightness = Brightness.light,
    Finder? held,
    RetroDesktopAppearance appearance = RetroDesktopAppearance.chisel,
  }) async {
    tester.view.physicalSize = const Size(600, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      WidgetsApp(
        color: _white,
        pageRouteBuilder: retroDesktopPages,
        debugShowCheckedModeBanner: false,
        builder: (context, app) => RetroDesktopTheme(
          data: RetroDesktopThemeData.classic(brightness)
              .copyWith(appearance: appearance),
          child: app!,
        ),
        home: Builder(
          builder: (context) => RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: RetroDesktopTheme.of(context).colors.platinum,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Align(alignment: Alignment.topLeft, child: child),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (held != null) {
      final press = await tester.startGesture(
        tester.getCenter(held),
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(press.up);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
    Color at(Offset p) {
      final i = (p.dy.floor() * 600 + p.dx.floor()) * 4;
      return Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]);
    }

    final middle = tester.getCenter(mark);
    return (
      [for (var i = 0.0; i < 14; i++) at(middle.translate(0, i))],
      [for (var i = 0.0; i < 14; i++) at(middle.translate(i, 0))],
    );
  }

  double contrast(Color a, Color b) {
    final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
    return x > y ? x / y : y / x;
  }

  void closedOnWhite((List<Color>, List<Color>) out) {
    for (final way in [out.$1, out.$2]) {
      expect(
        way.map((c) => contrast(c, _white)).reduce((a, b) => a > b ? a : b),
        greaterThan(2),
        reason: '$way',
      );
    }
  }

  // The box round its tick.
  final box = find.descendant(
    of: find.byType(RetroDesktopCheckbox),
    matching: find.byWidgetPredicate(
      (w) => w is SizedBox && w.width == 14 && w.height == 14,
    ),
  );
  final check = RetroDesktopCheckbox(
    value: false,
    onChanged: (_) {},
    semanticLabel: 'Water the plants',
  );

  testWidgets('a checkbox in a list box', (tester) async {
    closedOnWhite(
      await edges(
        tester,
        SizedBox(
          width: 300,
          child: RetroDesktopReorderableListView<int>(
            items: const [1],
            labelOf: (_) => 'Water the plants',
            onReorder: (_, _) {},
            itemBuilder: (_, _) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: check,
            ),
          ),
        ),
        box,
      ),
    );
  });

  testWidgets('a checkbox in a well', (tester) async {
    closedOnWhite(
      await edges(
        tester,
        RetroDesktopWell(padding: const EdgeInsets.all(20), child: check),
        box,
      ),
    );
  });

  testWidgets('a radio in a well', (tester) async {
    closedOnWhite(
      await edges(
        tester,
        SizedBox(
          width: 300,
          child: RetroDesktopWell(
            padding: const EdgeInsets.all(20),
            child: RetroDesktopRadioGroup<int>(
              labelText: 'Colour',
              showLabel: false,
              value: 2,
              onChanged: (_) {},
              options: const [
                RetroDesktopRadio(1, 'Ink'),
                RetroDesktopRadio(2, 'Wash'),
              ],
            ),
          ),
        ),
        // The first radio's face.
        find
            .byWidgetPredicate(
              (w) => w is SizedBox && w.width == 18 && w.height == 18,
            )
            .first,
      ),
    );
  });

  testWidgets('on the machine\'s grey its light edge stays white', (
    tester,
  ) async {
    final (down, right) = await edges(tester, check, box);
    // Out of the well, the white line and then the grey.
    final c = RetroDesktopThemeData.classic().colors;
    for (final way in [down, right]) {
      final grey = way.indexOf(c.platinum);
      expect(way[grey - 1], c.bevelLight, reason: '$way');
      expect(way.every((color) => contrast(color, _white) < 1.5), isTrue);
    }
  });

  // Its paper is the ground there as in a list box, and the held fill stepped
  // away from the window's grey instead: onto the paper's own colour.
  testWidgets('a row held in a well shows it in dark mode', (tester) async {
    final row = find.byType(RetroDesktopListTile);
    Future<Color> middle({required bool held}) async {
      final (_, right) = await edges(
        tester,
        SizedBox(
          width: 300,
          child: RetroDesktopWell(
            child: RetroDesktopListTile(
              title: const Text('Ink'),
              onPressed: () {},
            ),
          ),
        ),
        row,
        brightness: Brightness.dark,
        held: held ? row : null,
        appearance: RetroDesktopAppearance.platinum,
      );
      return right.last;
    }

    expect(
      contrast(await middle(held: false), await middle(held: true)),
      greaterThan(1.1),
    );
  });
}
