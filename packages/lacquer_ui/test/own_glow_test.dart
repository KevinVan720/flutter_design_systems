// What an app sets of a palette's light and a card's: the shagreen of a switch
// that is on, the polish of a field that is typed in, and the shadows round a
// card. All three were the look's own whatever the theme said.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';

const _blue = Color(0xFF2050E0);

Future<Shot> _show(
  WidgetTester tester,
  LacquerThemeData theme,
  Widget part, {
  bool typing = false,
}) async {
  window(tester, 480, 360);
  await tester.pumpWidget(
    LacquerApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      home: ColoredBox(
        color: theme.colors.background,
        child: Center(child: part),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (typing) {
    await tester.showKeyboard(find.byType(EditableText));
    // The caret blinks on, so it never settles.
    await settle(tester);
  }
  return shoot(tester);
}

void main() {
  setUpAll(loadLacquerFonts);

  for (final brightness in Brightness.values) {
    final own = brightness == Brightness.dark
        ? LacquerThemeData.dark()
        : LacquerThemeData.light();

    testWidgets('a switch that is on, in ${brightness.name} mode', (
      tester,
    ) async {
      final part = LacquerSwitch(value: true, onChanged: (_) {});
      double blue(Shot shot) {
        final face = tester.getRect(find.byType(LacquerSwitch));
        final mean = meanIn(
          shot,
          Rect.fromCenter(center: face.center, width: 20, height: 12),
        );
        return mean.b - mean.g;
      }

      final before = blue(await _show(tester, own, part));
      final after = blue(
        await _show(
          tester,
          own.copyWith(colors: own.colors.copyWith(shagreen: _blue)),
          part,
        ),
      );
      expect(before, lessThan(.05));
      expect(after, greaterThan(.12));
    });

    testWidgets('a field that is typed in, in ${brightness.name} mode', (
      tester,
    ) async {
      const part = SizedBox(width: 300, child: LacquerTextField());
      double blue(Shot shot) {
        final face = tester.getRect(find.byType(EditableText));
        final mean = meanIn(
          shot,
          Rect.fromCenter(center: face.center, width: 80, height: 12),
        );
        return mean.b - mean.r;
      }

      final before = blue(await _show(tester, own, part, typing: true));
      final after = blue(
        await _show(
          tester,
          own.copyWith(colors: own.colors.copyWith(focusOverlay: _blue)),
          part,
          typing: true,
        ),
      );
      expect(after - before, greaterThan(.02));
    });
  }

  test('a palette keeps them as it is copied and on its way to another', () {
    const own = LacquerColors.light;
    final given = own.copyWith(shagreen: _blue, focusOverlay: _blue);
    expect(given, isNot(own));
    expect(given.copyWith(metal: _blue).shagreen, _blue);
    expect(given.copyWith(metal: _blue).focusOverlay, _blue);
    final half = LacquerColors.lerp(own, given, .5);
    expect(half.shagreen, Color.lerp(own.shagreen, _blue, .5));
    expect(half.focusOverlay, Color.lerp(own.focusOverlay, _blue, .5));
    expect(LacquerColors.lerp(own, own.copyWith(), .5), own);
  });

  testWidgets('a card casts the shadows it is given, and one inside it none of '
      "the theme's", (tester) async {
    // Tests draw no shadow unless asked.
    debugDisableShadows = false;
    final own = LacquerThemeData.dark();
    Widget card(Widget child) => SizedBox(
      width: 240,
      child: LacquerCard(ornament: LacquerCardOrnament.quiet, child: child),
    );
    const inside = SizedBox(height: 80);
    Color beside(Shot shot) => shot.atOffset(
      tester.getRect(find.byType(LacquerCard).first).centerLeft -
          const Offset(4, 0),
    );

    final plain = beside(await _show(tester, own, card(inside)));

    final glowing = own.copyWith(
      cardStyle: const LacquerStyle(
        shadows: WidgetStatePropertyAll([
          BoxShadow(color: _blue, blurRadius: 12),
        ]),
      ),
    );
    final glow = beside(await _show(tester, glowing, card(inside)));

    await _show(tester, glowing, card(card(inside)));
    final lit = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where(
          (box) => switch (box.decoration) {
            ShapeDecoration(:final shadows?) => shadows.isNotEmpty,
            _ => false,
          },
        );
    debugDisableShadows = true;
    expect(plain, own.colors.background);
    expect(glow.b - glow.r, greaterThan(.1));
    expect(lit, hasLength(1));
  });
}
