// How far apart the lines stand, the outline alone, effects for one part, and
// how compact the controls are.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

const _shot = ValueKey('shot');

typedef _Picture = ({Uint8List bytes, int width, int height});

Widget _app(HologramThemeData theme, Widget child) => MediaQuery(
  data: const MediaQueryData(size: Size(800, 600), devicePixelRatio: 2),
  child: HologramApp(
    theme: theme,
    darkTheme: theme,
    home: Center(
      child: RepaintBoundary(
        key: _shot,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(width: 300, child: child),
        ),
      ),
    ),
  ),
);

Future<_Picture> _picture(
  WidgetTester tester,
  HologramThemeData theme,
  Widget child,
) async {
  await tester.pumpWidget(_app(theme, child));
  await tester.pumpAndSettle();
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  return (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: 2);
    final data = await image.toByteData();
    final out = (
      bytes: data!.buffer.asUint8List(),
      width: image.width,
      height: image.height,
    );
    image.dispose();
    return out;
  }))!;
}

double _luminance(int r, int g, int b) =>
    Color.fromARGB(255, r, g, b).computeLuminance();

double _contrast(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

/// The lowest contrast of [ink] over the middle of [p], on [ground] where the
/// picture lets it through.
double _worst(_Picture p, Color ink, Color ground) {
  final words = ink.computeLuminance();
  var worst = double.infinity;
  int over(int value, int alpha, double under) =>
      (value + under * 255 * (255 - alpha) / 255).round().clamp(0, 255);
  for (var y = p.height ~/ 3; y < p.height * 2 ~/ 3; y++) {
    for (var x = p.width ~/ 3; x < p.width * 2 ~/ 3; x += 7) {
      final i = (y * p.width + x) * 4;
      final a = p.bytes[i + 3];
      worst = math.min(
        worst,
        _contrast(
          words,
          _luminance(
            over(p.bytes[i], a, ground.r),
            over(p.bytes[i + 1], a, ground.g),
            over(p.bytes[i + 2], a, ground.b),
          ),
        ),
      );
    }
  }
  return worst;
}

void _nothing() {}

/// The parts tried, each with its own style, and the theme with that style
/// for its kind.
final _parts =
    <
      String,
      (
        Widget Function(RawStyle? style),
        HologramThemeData Function(HologramThemeData theme, RawStyle style),
      )
    >{
      'button': (
        (s) => HologramButton(
          style: s,
          onPressed: _nothing,
          child: const Text('Save'),
        ),
        (t, s) => t.copyWith(buttonStyle: s),
      ),
      'text field': (
        (s) => HologramTextField(style: s, semanticLabel: 'Name'),
        (t, s) => t.copyWith(textFieldStyle: s),
      ),
      'checkbox': (
        (s) => HologramCheckbox(
          style: s,
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Post',
        ),
        (t, s) => t.copyWith(checkboxStyle: s),
      ),
      'slider': (
        (s) => HologramSlider(
          style: s,
          value: 0.4,
          onChanged: (_) {},
          semanticLabel: 'Volume',
        ),
        (t, s) => t.copyWith(sliderStyle: s),
      ),
      'card': (
        (s) => HologramCard(style: s, child: const Text('A note')),
        (t, s) => t.copyWith(cardStyle: s),
      ),
    };

void main() {
  setUpAll(loadSora);
  final themes = {
    'night': HologramThemeData.dark(),
    'day': HologramThemeData.light(),
  };

  for (final MapEntry(key: name, value: (build, kind)) in _parts.entries) {
    testWidgets('$name: the app, its kind and its own style agree', (
      tester,
    ) async {
      const own = HologramEffects(pitch: 6, fill: 0.3, raster: 1.4, bloom: 0.5);
      final theme = themes['night']!;
      final asItIs = (await _picture(tester, theme, build(null))).bytes;
      final app = (await _picture(
        tester,
        theme.copyWith(effects: own),
        build(null),
      )).bytes;
      expect(app, isNot(equals(asItIs)), reason: 'the app');
      expect(
        (await _picture(tester, kind(theme, own.asStyle()), build(null))).bytes,
        equals(app),
        reason: 'its kind',
      );
      expect(
        (await _picture(tester, theme, build(own.asStyle()))).bytes,
        equals(app),
        reason: 'its own',
      );
      // The nearest wins.
      expect(
        (await _picture(
          tester,
          theme.copyWith(effects: own),
          build(HologramEffects.calm.asStyle()),
        )).bytes,
        equals(asItIs),
        reason: 'back to calm',
      );
    });
  }

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('$name: words read on a pane at every pitch', (tester) async {
      const pane = HologramCard(child: SizedBox(height: 160));
      for (final effects in [
        HologramEffects.calm,
        HologramEffects.fullProjection,
      ]) {
        final inks = [theme.colors.ink, theme.colors.inkMuted];
        Future<List<double>> read(double pitch) async {
          final p = await _picture(
            tester,
            theme.copyWith(effects: effects.copyWith(pitch: pitch)),
            pane,
          );
          return [for (final ink in inks) _worst(p, ink, theme.colors.room)];
        }

        // As well as at the look's own pitch.
        final own = await read(3);
        for (final pitch in [5.0, 6.0]) {
          final now = await read(pitch);
          for (final (i, ink) in inks.indexed) {
            expect(now[i], greaterThan(own[i] * 0.9), reason: '$ink at $pitch');
          }
        }
      }
    });

    testWidgets('$name: an outline alone still shows its states', (
      tester,
    ) async {
      final bare = theme.copyWith(effects: const HologramEffects(fill: 0));
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      Widget button({VoidCallback? press = _nothing}) => HologramButton(
        onPressed: press,
        statesController: states,
        child: const SizedBox(width: 60, height: 10),
      );
      final seen = <String, Uint8List>{
        'rest': (await _picture(tester, bare, button())).bytes,
        'off': (await _picture(tester, bare, button(press: null))).bytes,
      };
      for (final s in [
        WidgetState.hovered,
        WidgetState.pressed,
        WidgetState.focused,
      ]) {
        await tester.pumpWidget(_app(bare, button()));
        states.update(s, true);
        seen[s.name] = (await _picture(tester, bare, button())).bytes;
        states.update(s, false);
        await tester.pumpAndSettle();
      }
      final all = seen.entries.toList();
      for (var i = 0; i < all.length; i++) {
        for (var j = i + 1; j < all.length; j++) {
          expect(
            all[i].value,
            isNot(equals(all[j].value)),
            reason: '${all[i].key} looks as ${all[j].key}',
          );
        }
      }
    });
  }

  testWidgets('compact controls are 8 lower and 4 narrower each side', (
    tester,
  ) async {
    Future<Size> sizeOf(HologramDensity density, [RawStyle? style]) async {
      await tester.pumpWidget(
        _app(
          HologramThemeData.dark().copyWith(density: density),
          Center(
            child: HologramButton(
              onPressed: _nothing,
              style: style,
              child: const Text('Save the draft'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(HologramSurface));
    }

    final now = await sizeOf(HologramDensity.standard);
    final less = await sizeOf(HologramDensity.compact);
    expect(now.height, 40);
    expect(less.height, 32);
    expect(now.width - less.width, 8);
    // A style's own size and room are taken as they are.
    const own = RawStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, 52)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
    );
    expect(
      await sizeOf(HologramDensity.compact, own),
      await sizeOf(HologramDensity.standard, own),
    );
  });
}
