// A place at rest has a face on the bar, the rail and the drawer only where the segments' style gives it something to draw. A
// style that speaks of the chosen segment alone, or of words, put a raised plate under every other place.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

final _items = [
  for (final (word, glyph) in const [
    ('Home', NeumorphicGlyphs.house),
    ('Devices', NeumorphicGlyphs.lamp),
    ('Settings', NeumorphicGlyphs.settings),
  ])
    NeumorphicNavItem(label: Text(word), icon: Icon(glyph), onPressed: () {}),
];

const _fill = Color(0xFFF44336);

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final (name, nav) in [
    ('the bar', NeumorphicNavigationBar(items: _items)),
    ('the rail', NeumorphicNavigationRail(items: _items)),
    ('the drawer', NeumorphicNavigationDrawer(items: _items)),
  ]) {
    Future<int> faces(WidgetTester tester, NeumorphicStyle? segments) async {
      await tester.pumpWidget(
        NeumorphicApp(
          debugShowCheckedModeBanner: false,
          theme: NeumorphicThemeData.porcelain().copyWith(
            segmentedButtonStyle: segments,
          ),
          home: Align(alignment: Alignment.bottomCenter, child: nav),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      return tester.widgetList(find.byType(NeumorphicSurface)).length;
    }

    testWidgets('$name stays flat under a style for the chosen one', (
      tester,
    ) async {
      final plain = await faces(tester, null);
      expect(
        await faces(
          tester,
          NeumorphicStyle(
            depth: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? .5 : null,
            ),
          ),
        ),
        plain,
      );
      expect(
        await faces(
          tester,
          const NeumorphicStyle(
            textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
          ),
        ),
        plain,
      );
    });

    testWidgets('$name draws the fill a style gives every place', (
      tester,
    ) async {
      final plain = await faces(tester, null);
      expect(
        await faces(
          tester,
          const NeumorphicStyle(backgroundColor: WidgetStatePropertyAll(_fill)),
        ),
        plain + _items.length - 1,
      );
    });
  }
}
