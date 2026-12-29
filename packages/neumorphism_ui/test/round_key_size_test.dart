// A round key is as large as its style says: its disc, not only the room it takes.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _glyph = Icon(IconData(0x41));

const _styles = {
  'a size it holds to': (
    NeumorphicStyle(fixedSize: WidgetStatePropertyAll(Size.square(56))),
    56.0,
  ),
  'a height it holds to': (
    NeumorphicStyle(fixedSize: WidgetStatePropertyAll(Size.fromHeight(56))),
    56.0,
  ),
  'a least size': (
    NeumorphicStyle(minimumSize: WidgetStatePropertyAll(Size(0, 60))),
    60.0,
  ),
};

void main() {
  setUpAll(neumorphicLoadFonts);

  for (final MapEntry(key: name, value: (style, size)) in _styles.entries) {
    for (final fromTheme in [true, false]) {
      testWidgets('$name from the ${fromTheme ? 'theme' : 'key'}', (
        tester,
      ) async {
        final colors = NeumorphicThemeData.porcelain(Brightness.light).colors;
        final own = fromTheme ? null : style;
        await tester.pumpWidget(
          NeumorphicApp(
            theme: NeumorphicThemeData(
              colors: colors,
              iconButtonStyle: fromTheme ? style : null,
              filledButtonStyle: fromTheme ? style : null,
            ),
            brightness: Brightness.light,
            home: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NeumorphicRoundButton(_glyph, style: own, onPressed: () {}),
                  NeumorphicRoundButton.filled(
                    _glyph,
                    semanticLabel: 'Send',
                    size: 44,
                    style: own,
                    onPressed: () {},
                  ),
                  // Out of use it stays where it was.
                  NeumorphicRoundButton.filled(
                    _glyph,
                    semanticLabel: 'Send',
                    size: 44,
                    style: own,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final keys = find.byType(NeumorphicRoundButton);
        for (var i = 0; i < 3; i++) {
          final box = tester.getRect(keys.at(i));
          expect(box.size, Size.square(size), reason: 'key $i');
          // The glyph is the middle of the disc: it shows where that is.
          final glyph = tester.getCenter(
            find.descendant(of: keys.at(i), matching: find.byType(RichText)),
          );
          expect(glyph.dx, moreOrLessEquals(box.center.dx, epsilon: .6));
          expect(glyph.dy, moreOrLessEquals(box.center.dy, epsilon: .6));
        }
      });
    }
  }
}
