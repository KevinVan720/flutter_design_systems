// NeumorphicColors.accentMark: the accent's marks take a colour of their own where an app sets one, and only they.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/plain_page.dart';

const _mark = Color(0xFF86A2DA);

void main() {
  final given = NeumorphicThemeData.from(
    background: const Color(0xFFEEEAE2),
    pigment: const Color(0xFF2F4A7A),
    brightness: Brightness.dark,
  ).colors;

  test('without one the marks are the accent', () {
    expect(given.accentMark, given.accent);
    expect(
      NeumorphicThemeData.light().colors.accentMark,
      NeumorphicThemeData.light().colors.accent,
    );
  });

  test('it is a colour of the palette like the others', () {
    final marked = given.copyWith(pigmentMark: _mark);
    expect(marked.accentMark, _mark);
    expect(marked.accent, given.accent);
    expect(marked, isNot(given));
    expect(marked.copyWith(text: given.text).accentMark, _mark);
    expect(NeumorphicColors.lerp(given, marked, 0).accentMark, given.accent);
    expect(NeumorphicColors.lerp(given, marked, 1).accentMark, _mark);
    // A new accent does not keep the old one's marks.
    const other = Color(0xFFB85C2E);
    expect(marked.copyWith(pigment: other).accentMark, other);
  });

  testWidgets('a chosen icon is drawn in it', (tester) async {
    for (final (colors, ink) in [
      (given, given.accent),
      (given.copyWith(pigmentMark: _mark), _mark),
    ]) {
      await tester.pumpWidget(
        WidgetsApp(
          color: colors.background,
          pageRouteBuilder: neumorphicPages,
          home: NeumorphicTheme(
            data: NeumorphicThemeData(colors: colors),
            child: plainPage(
              NeumorphicNavigationBar(
                items: const [
                  NeumorphicNavItem(
                    label: Text('Home'),
                    icon: Icon(NeumorphicGlyphs.house),
                  ),
                  NeumorphicNavItem(
                    label: Text('Search'),
                    icon: Icon(NeumorphicGlyphs.search),
                  ),
                ],
                onDestinationSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final glyph = tester.widget<RichText>(
        find.descendant(
          of: find.byIcon(NeumorphicGlyphs.house),
          matching: find.byType(RichText),
        ),
      );
      expect(glyph.text.style!.color, ink);
    }
  });
}
