// What an app can change: for all of it, for one kind of part, for one part.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

const _green = Color(0xFF12A05F), _red = Color(0xFFC02020);

Widget _switch({HyperStyle? style}) =>
    HyperSwitch(value: true, onChanged: (_) {}, style: style);

Future<Color> _track(WidgetTester tester) async {
  final box = tester.getRect(find.byType(HyperSwitch));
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
    const own = HyperFeel(accent: _green), one = HyperFeel(accent: _red);
    await show(tester, _switch());
    expect(near(await _track(tester), HyperColors.light.accent), isTrue);
    await show(tester, _switch(), feel: own);
    expect(near(await _track(tester), _green), isTrue);
    await show(
      tester,
      _switch(),
      theme: HyperThemeData.light(switchStyle: own.asStyle()),
    );
    expect(near(await _track(tester), _green), isTrue);
    await show(
      tester,
      _switch(style: one.asStyle()),
      theme: HyperThemeData.light(switchStyle: own.asStyle()),
      feel: const HyperFeel(accent: Color(0xFF000000)),
    );
    expect(near(await _track(tester), _red), isTrue);
    await clear(tester);
  });

  testWidgets('the corners of a card', (tester) async {
    Future<Color> corner(double corners) async {
      await show(
        tester,
        const HyperCard(child: SizedBox(width: 200, height: 80)),
        feel: HyperFeel(corners: corners),
      );
      final box = tester.getRect(find.byType(HyperCard));
      return colorAt(
        tester,
        await seen(tester),
        box.topLeft + const Offset(1, 1),
      );
    }

    expect(near(await corner(1), HyperColors.light.page), isTrue);
    expect(near(await corner(0), HyperColors.light.card), isTrue);
    await clear(tester);
  });

  testWidgets('the corners of a group of buttons', (tester) async {
    Future<Color> corner(double corners) async {
      await show(
        tester,
        HyperButtonGroup(
          items: [
            for (final label in ['Cut', 'Copy'])
              HyperButtonGroupItem(label: label, onPressed: () {}),
          ],
        ),
        feel: HyperFeel(corners: corners),
      );
      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(HyperButtonGroup),
              matching: find.byType(HyperSurface),
            )
            .first,
      );
      return colorAt(
        tester,
        await seen(tester),
        box.topLeft + const Offset(1, 1),
      );
    }

    expect(near(await corner(1), HyperColors.light.page), isTrue);
    expect(near(await corner(0), HyperColors.light.page), isFalse);
    await clear(tester);
  });

  testWidgets('how close the parts stand', (tester) async {
    double height() => tester.getSize(find.byType(HyperButton)).height;
    const button = HyperButton(onPressed: null, child: Text('Move'));
    await show(tester, button);
    final usual = height();
    await show(
      tester,
      button,
      theme: HyperThemeData.light(density: const RawDensity(vertical: -2)),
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
          HyperButton(onPressed: null, child: Text('button')),
        ],
      ),
      theme: HyperThemeData.light(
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
    const a = HyperFeel(corners: 1, accent: _green);
    const b = HyperFeel(corners: 0, accent: _red);
    final half = HyperFeel.lerp(a, b, 0.5);
    expect(half.corners, 0.5);
    expect(half.accent, Color.lerp(_green, _red, 0.5));
    expect(HyperFeel.lerp(a, b, 1), b);
    expect(a.merge(null), a);
  });
}
