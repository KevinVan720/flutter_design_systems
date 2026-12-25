// A button's own style, its kind's on the theme, and the light, the room and
// the speed they give it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';

const _shot = ValueKey('shot');

Widget _app(PolariscopeThemeData theme, Widget child) => PolariscopeApp(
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
  PolariscopeThemeData theme,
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
        Widget Function(PolariscopeStyle? style),
        PolariscopeThemeData Function(
          PolariscopeThemeData theme,
          PolariscopeStyle s,
        ),
      )
    >{
      'button': (
        (s) => PolariscopeButton(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(buttonStyle: s),
      ),
      'primary button': (
        (s) => PolariscopeButton.primary(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(primaryButtonStyle: s),
      ),
      'text button': (
        (s) => PolariscopeButton.text(
          style: s,
          onPressed: _nothing,
          child: const Text('Save draft'),
        ),
        (t, s) => t.copyWith(textButtonStyle: s),
      ),
      'icon button': (
        (s) => PolariscopeIconButton(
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
    'night': PolariscopeThemeData.night(),
    'day': PolariscopeThemeData.day(),
  };
  const ink = PolariscopeStyle(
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

  // The bands a button on [theme] shows at rest. Tests draw without the
  // shader, so they are asked of the plastic rather than read off a picture.
  Future<PolariscopeBands> bands(
    WidgetTester tester,
    PolariscopeThemeData theme, [
    PolariscopeStyle? style,
  ]) async {
    final words = GlobalKey();
    await tester.pumpWidget(
      _app(
        theme,
        PolariscopeButton(
          style: style,
          onPressed: _nothing,
          child: KeyedSubtree(key: words, child: const Text('Save draft')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return PolariscopePlastic.maybeOf(words.currentContext!)!.bands!;
  }

  testWidgets('bands for the app, for its kind and for one button', (
    tester,
  ) async {
    final theme = themes['night']!;
    expect(await bands(tester, theme), theme.effects.bands);
    for (final (style, given) in [
      (PolariscopeBands.none.asStyle(), PolariscopeBands.none),
      (PolariscopeBands.rich.asStyle(), PolariscopeBands.rich),
      (PolariscopeEffects.vivid.asStyle(), PolariscopeEffects.vivid.bands),
    ]) {
      expect(await bands(tester, theme, style), given);
      expect(await bands(tester, theme.copyWith(buttonStyle: style)), given);
    }
  });

  testWidgets("a button's own effects win over its kind's bands", (
    tester,
  ) async {
    final theme = themes['night']!.copyWith(
      buttonStyle: PolariscopeBands.rich.asStyle(),
    );
    expect(
      await bands(tester, theme, PolariscopeEffects.vivid.asStyle()),
      PolariscopeEffects.vivid.bands,
    );
  });

  testWidgets('compact is 8 lower and 4 narrower each side', (tester) async {
    final (build, _) = _buttons['button']!;
    Future<Size> at(
      PolariscopeDensity density, [
      PolariscopeStyle? style,
    ]) async {
      await tester.pumpWidget(
        _app(
          PolariscopeThemeData.night().copyWith(density: density),
          build(style),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(Moulding));
    }

    final now = await at(PolariscopeDensity.standard);
    final less = await at(PolariscopeDensity.compact);
    expect(now.height, 40);
    expect(less.height, 32);
    expect(now.width - less.width, 8);
    const own = PolariscopeStyle(
      minimumSize: WidgetStatePropertyAll(Size(40, 52)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
    );
    expect(
      await at(PolariscopeDensity.compact, own),
      await at(PolariscopeDensity.standard, own),
    );
  });

  testWidgets('a longer release takes longer', (tester) async {
    Future<int> framesAfterAPress(PolariscopeMotion motion) async {
      final (build, _) = _buttons['button']!;
      await tester.pumpWidget(
        _app(
          PolariscopeThemeData.night().copyWith(motion: motion),
          build(null),
        ),
      );
      await tester.pumpAndSettle();
      final press = await tester.startGesture(
        tester.getCenter(find.byType(PolariscopeButton)),
      );
      await tester.pumpAndSettle();
      await press.up();
      return tester.pumpAndSettle(const Duration(milliseconds: 16));
    }

    final own = await framesAfterAPress(const PolariscopeMotion());
    final slow = await framesAfterAPress(
      const PolariscopeMotion(release: Duration(milliseconds: 750)),
    );
    expect(slow, greaterThan(own * 2));
  });
}
