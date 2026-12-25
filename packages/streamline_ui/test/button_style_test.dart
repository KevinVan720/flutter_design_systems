// A button's own style, its kind's on the theme, and the light, the room,
// the speed and the typeface a theme gives it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:streamline_ui/src/material/part.dart';

const _shot = ValueKey('shot');

Widget _app(StreamlineThemeData theme, Widget child) => StreamlineApp(
  theme: theme,
  darkTheme: theme,
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

Future<Uint8List> _picture(
  WidgetTester tester,
  StreamlineThemeData theme,
  Widget child,
) async {
  await tester.pumpWidget(_app(theme, child));
  await tester.pumpAndSettle();
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  return (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: 2);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

void _nothing() {}

/// The buttons, each with its own style, and the theme with that style for
/// its kind.
final _buttons =
    <
      String,
      (
        Widget Function(StreamlineStyle? style),
        StreamlineThemeData Function(
          StreamlineThemeData theme,
          StreamlineStyle s,
        ),
      )
    >{
      'button': (
        (s) => StreamlineButton(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(buttonStyle: s),
      ),
      'primary button': (
        (s) => StreamlineButton.primary(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(primaryButtonStyle: s),
      ),
      'chrome button': (
        (s) => StreamlineButton.chrome(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(chromeButtonStyle: s),
      ),
      'text button': (
        (s) => StreamlineButton.text(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(textButtonStyle: s),
      ),
      'icon button': (
        (s) => StreamlineIconButton(
          style: s,
          onPressed: _nothing,
          semanticLabel: 'Close',
          icon: const Text('A'),
        ),
        (t, s) => t.copyWith(iconButtonStyle: s),
      ),
    };

void main() {
  final themes = {
    'night': StreamlineThemeData.night(),
    'day': StreamlineThemeData.day(),
  };
  const ink = StreamlineStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6F5C)),
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(4))),
    minimumSize: WidgetStatePropertyAll(Size(90, 52)),
  );

  for (final MapEntry(key: name, value: (build, kind)) in _buttons.entries) {
    for (final MapEntry(key: mode, value: theme) in themes.entries) {
      testWidgets('$name, $mode: its own style and its kind\'s agree', (
        tester,
      ) async {
        final asItIs = await _picture(tester, theme, build(null));
        final own = await _picture(tester, theme, build(ink));
        expect(own, isNot(equals(asItIs)));
        expect(
          await _picture(tester, kind(theme, ink), build(null)),
          equals(own),
        );
      });
    }
  }

  testWidgets('a finish for the app and for one button are the same finish', (
    tester,
  ) async {
    final (build, kind) = _buttons['chrome button']!;
    for (final theme in themes.values) {
      final asItIs = await _picture(tester, theme, build(null));
      for (final (own, app) in [
        (
          StreamlineFinish.brushed.asStyle(),
          theme.effects.copyWith(finish: StreamlineFinish.brushed),
        ),
        (StreamlineEffects.quiet.asStyle(), StreamlineEffects.quiet),
      ]) {
        final one = await _picture(tester, theme, build(own));
        expect(one, isNot(equals(asItIs)));
        expect(await _picture(tester, kind(theme, own), build(null)), one);
        expect(
          await _picture(tester, theme.copyWith(effects: app), build(null)),
          one,
        );
      }
    }
  });

  testWidgets("a button's own effects win over its kind's finish", (
    tester,
  ) async {
    final (build, kind) = _buttons['chrome button']!;
    final theme = themes['day']!;
    final own = StreamlineEffects.standard.asStyle();
    expect(
      await _picture(
        tester,
        kind(theme, StreamlineFinish.brushed.asStyle()),
        build(own),
      ),
      await _picture(tester, theme, build(own)),
    );
  });

  testWidgets('compact is 8 lower and 4 narrower each side', (tester) async {
    final (build, _) = _buttons['button']!;
    Future<Size> at(StreamlineDensity density, [StreamlineStyle? style]) async {
      await tester.pumpWidget(
        _app(
          StreamlineThemeData.night().copyWith(density: density),
          build(style),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(MetalPart));
    }

    final now = await at(StreamlineDensity.standard);
    final less = await at(StreamlineDensity.compact);
    expect(now.height, 46);
    expect(less.height, 38);
    expect(now.width - less.width, 8);
    const own = StreamlineStyle(
      minimumSize: WidgetStatePropertyAll(Size(40, 52)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    );
    expect(
      await at(StreamlineDensity.compact, own),
      await at(StreamlineDensity.standard, own),
    );
  });

  testWidgets('a longer release takes longer', (tester) async {
    Future<int> framesAfterAPress(StreamlineMotion motion) async {
      final (build, _) = _buttons['button']!;
      await tester.pumpWidget(
        _app(StreamlineThemeData.night().copyWith(motion: motion), build(null)),
      );
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.byType(StreamlineButton)),
      );
      await tester.pumpAndSettle();
      await press.up();
      return tester.pumpAndSettle(const Duration(milliseconds: 16));
    }

    final own = await framesAfterAPress(const StreamlineMotion());
    final slow = await framesAfterAPress(
      const StreamlineMotion(release: Duration(milliseconds: 750)),
    );
    expect(slow, greaterThan(own * 2));
  });

  test('a typeface of its own stays through a change of colours', () {
    final theme = StreamlineThemeData(
      textTheme: StreamlineTextTheme.from(
        const StreamlineColors.day(),
        fontFamily: 'Futura',
      ),
    ).copyWith(colors: const StreamlineColors.night());
    expect(theme.textTheme.legend.fontFamily, 'Futura');
    expect(
      theme.textTheme.legend.fontFamilyFallback,
      contains('packages/streamline_ui/Noto Kufi Arabic'),
    );
    expect(theme.textTheme.legend.color, const StreamlineColors.night().ink);
    expect(
      StreamlineThemeData.night().textTheme.legend.fontFamily,
      'packages/streamline_ui/Jost',
    );
  });
}
