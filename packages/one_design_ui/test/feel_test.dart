// What an app can change: for all of it, for one kind of part, for one part.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

const _green = Color(0xFF12A05F), _red = Color(0xFFC02020);

Widget _switch({OneStyle? style}) =>
    OneSwitch(value: true, onChanged: (_) {}, style: style);

Future<Color> _track(WidgetTester tester) async {
  final box = tester.getRect(find.byType(OneSwitch));
  return colorAt(
    tester,
    await seen(tester),
    box.centerLeft + const Offset(12, 0),
  );
}

void main() {
  testWidgets('the accent, from the app, a kind of part and one part', (
    tester,
  ) async {
    const own = OneFeel(accent: _green), one = OneFeel(accent: _red);
    await show(tester, _switch());
    expect(near(await _track(tester), OneColors.light.accent), isTrue);
    await show(tester, _switch(), feel: own);
    expect(near(await _track(tester), _green), isTrue);
    await show(
      tester,
      _switch(),
      theme: OneThemeData.light(switchStyle: own.asStyle()),
    );
    expect(near(await _track(tester), _green), isTrue);
    await show(
      tester,
      _switch(style: one.asStyle()),
      theme: OneThemeData.light(switchStyle: own.asStyle()),
      feel: const OneFeel(accent: Color(0xFF000000)),
    );
    expect(near(await _track(tester), _red), isTrue);
    await clear(tester);
  });

  testWidgets('the corners of a card', (tester) async {
    Future<Color> corner(double corners) async {
      await show(
        tester,
        const OneCard(child: SizedBox(width: 200, height: 80)),
        feel: OneFeel(corners: corners),
      );
      final box = tester.getRect(find.byType(OneCard));
      return colorAt(
        tester,
        await seen(tester),
        box.topLeft + const Offset(1, 1),
      );
    }

    expect(near(await corner(1), OneColors.light.page), isTrue);
    expect(near(await corner(0), OneColors.light.card), isTrue);
    await clear(tester);
  });

  testWidgets('how close the parts stand', (tester) async {
    // What is drawn: the place to hit stays as it is.
    double height() => tester
        .getSize(
          find.descendant(
            of: find.byType(OneButton),
            matching: find.byType(OneSurface),
          ),
        )
        .height;
    const button = OneButton(onPressed: null, child: Text('Move'));
    await show(tester, button);
    final usual = height();
    await show(
      tester,
      button,
      theme: OneThemeData.light(density: const RawDensity(vertical: -2)),
    );
    expect(height(), lessThan(usual));
    await clear(tester);
  });

  testWidgets('its own typeface', (tester) async {
    await show(
      tester,
      const Column(
        children: [
          Text('look'),
          OneButton(onPressed: null, child: Text('button')),
        ],
      ),
      theme: OneThemeData.light(
        typeface: const RawTypeface(family: 'Inter', fallback: ['Noto Sans']),
      ),
    );
    for (final words in ['look', 'button']) {
      final text = tester.renderObject<RenderParagraph>(find.text(words)).text;
      expect(text.style?.fontFamily, 'Inter', reason: words);
    }
    await clear(tester);
  });

  test('a feel between two others', () {
    const a = OneFeel(corners: 1, accent: _green);
    const b = OneFeel(corners: 0, accent: _red);
    final half = OneFeel.lerp(a, b, 0.5);
    expect(half.corners, 0.5);
    expect(half.accent, Color.lerp(_green, _red, 0.5));
    expect(OneFeel.lerp(a, b, 1), b);
    expect(a.merge(null), a);
  });
}
