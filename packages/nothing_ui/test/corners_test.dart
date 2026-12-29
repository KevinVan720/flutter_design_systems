// The theme's corners are every part's: in a theme of small corners nothing is
// round but what is a circle by itself.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'every_part.dart';
import 'support.dart';

final _square = NothingThemeData.light(corners: const NothingCorners.all(4));

// Circles by themselves: checks, knobs, the marks of steps and of work.
const _circles = {
  'checkbox group',
  'choices',
  'colour picker',
  'data table with more',
  'dial',
  'range slider',
  'slider',
  'steps',
  'timeline',
  'work',
};

void main() {
  setUpAll(nothingLoadFonts);

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('$name has the corners of its theme', (tester) async {
      await show(tester, build(), theme: _square, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      final round = [
        for (final surface in tester.widgetList<NothingSurface>(
          find.byType(NothingSurface),
        ))
          if (surface.face.radius > 4 && surface.face.corners == null)
            surface.face.radius,
      ];
      expect(round, isEmpty, skip: _circles.contains(name));
    });
  }

  testWidgets('the chosen row of a short list and the chosen day have the '
      'corners of their theme', (tester) async {
    await show(
      tester,
      theme: _square,
      NothingSelect<String>.pill(
        value: 'Name',
        items: const [
          NothingSelectItem(value: 'Name', label: 'Name'),
          NothingSelectItem(value: 'Date', label: 'Date'),
        ],
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Name'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final rows = tester.widgetList<NothingSurface>(
      find.ancestor(
        of: find.text('Name').last,
        matching: find.byType(NothingSurface),
      ),
    );
    expect([for (final row in rows) row.face.radius], everyElement(4));
  });
}
