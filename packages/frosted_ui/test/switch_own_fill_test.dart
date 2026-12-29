// A switch with a fill of the app's own shows that fill, in light mode and in
// dark, on, off, held and disabled: neither the ink nor the act's tint lies
// over it. Its check is in the words' ink, as a checkbox's is, or in the ink
// that reads where that one doesn't, and in the app's own where it gives one.
// In light mode the fill stood under the ink, a line of it left round the
// track, and with a fill for on alone the knob jumped to the other end.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

const _green = Color(0xFF2F7D5B);
const _navy = Color(0xFF101B3D);
const _pale = Color(0xFFF3EFD8);

// What the switch stands on.
const _ground = Color(0xFF808080);

const _filled = FrostedStyle(backgroundColor: WidgetStatePropertyAll(_green));

// As the switch's documentation has it: a fill while it is on alone.
final _filledOn = FrostedStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? _green : null,
  ),
);

final _switch = find.byType(FrostedSwitch);

Future<void> _show(
  WidgetTester tester,
  Brightness brightness, {
  required FrostedStyle style,
  bool value = true,
  bool enabled = true,
}) async {
  var on = value;
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      home: ColoredBox(
        color: _ground,
        child: Center(
          child: StatefulBuilder(
            builder: (context, setState) => FrostedSwitch(
              value: on,
              semanticLabel: 'Face ID',
              onChanged: enabled ? (v) => setState(() => on = v) : null,
              style: style,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _track =>
    find.descendant(of: _switch, matching: find.byType(FrostedGlass)).first;

Finder get _knob =>
    find.descendant(of: _switch, matching: find.byType(FrostedGlass)).last;

/// The colour drawn on the track 3 in from the end the knob has left, where
/// neither the check nor the knob stands.
Future<Color> _drawn(WidgetTester tester, {required bool on}) async {
  final track = tester.getRect(_track);
  final at = Offset(on ? track.left + 3 : track.right - 3, track.center.dy);
  final app = tester.element(find.byType(WidgetsApp).first);
  return (await tester.runAsync(() async {
    final image = await captureImage(app);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final scale =
        image.width /
        tester.view.physicalSize.width *
        tester.view.devicePixelRatio;
    final i =
        ((at.dy * scale).floor() * image.width + (at.dx * scale).floor()) * 4;
    image.dispose();
    return Color.fromARGB(
      255,
      data!.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  }))!;
}

/// How much of [fill] is in [drawn], laid over the ground; that nothing else
/// is in it.
double _share(Color drawn, Color fill) {
  final share = (drawn.r - _ground.r) / (fill.r - _ground.r);
  final mixed = Color.lerp(_ground, fill, share)!;
  expect(drawn.g, moreOrLessEquals(mixed.g, epsilon: .02));
  expect(drawn.b, moreOrLessEquals(mixed.b, epsilon: .02));
  return share;
}

Color _check(WidgetTester tester) => tester
    .widget<FrostedGlyph>(
      find.descendant(of: _switch, matching: find.byType(FrostedGlyph)),
    )
    .color!;

void main() {
  for (final brightness in Brightness.values) {
    final mode = brightness.name;
    for (final value in [true, false]) {
      final state = value ? 'on' : 'off';

      testWidgets('an app sees its fill, $state, $mode', (tester) async {
        await _show(tester, brightness, style: _filled, value: value);
        expect(
          _share(await _drawn(tester, on: value), _green),
          moreOrLessEquals(1, epsilon: .02),
        );
      });

      testWidgets('an app sees its fill held, $state, $mode', (tester) async {
        await _show(tester, brightness, style: _filled, value: value);
        final finger = await tester.startGesture(tester.getCenter(_switch));
        await tester.pumpAndSettle();
        final share = _share(await _drawn(tester, on: value), _green);
        // A press fades the whole switch a little.
        expect(share, inExclusiveRange(.6, 1));
        await finger.cancel();
        await tester.pumpAndSettle();
      });

      testWidgets('an app sees its fill disabled, $state, $mode', (
        tester,
      ) async {
        await _show(
          tester,
          brightness,
          style: _filled,
          value: value,
          enabled: false,
        );
        final share = _share(await _drawn(tester, on: value), _green);
        expect(share, inExclusiveRange(.2, .8));
      });
    }

    testWidgets("the check on an app's fill reads, $mode", (tester) async {
      final words = FrostedThemeData.opal(brightness).colorScheme.textPrimary;
      await _show(tester, brightness, style: _filled);
      expect(_check(tester), words);
      for (final fill in const [_green, _navy, _pale]) {
        await _show(
          tester,
          brightness,
          style: FrostedStyle(backgroundColor: WidgetStatePropertyAll(fill)),
        );
        expect(
          FrostedThemeData.contrast(_check(tester), fill),
          greaterThanOrEqualTo(3),
          reason: '$fill',
        );
      }
      const own = Color(0xFFFFD84D);
      await _show(
        tester,
        brightness,
        style: const FrostedStyle(
          backgroundColor: WidgetStatePropertyAll(_green),
          foregroundColor: WidgetStatePropertyAll(own),
        ),
      );
      expect(_check(tester), own);
    });

    testWidgets('with a fill for on alone the knob slides, $mode', (
      tester,
    ) async {
      await _show(tester, brightness, style: _filledOn, value: false);
      double at() => tester.getRect(_knob).left - tester.getRect(_track).left;
      final off = at();
      for (final on in [true, false]) {
        final from = at();
        await tester.tap(_switch);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        expect(at(), inExclusiveRange(off, off + 18), reason: 'on: $on');
        await tester.pumpAndSettle();
        expect(at(), isNot(from));
        if (on) {
          expect(
            _share(await _drawn(tester, on: true), _green),
            moreOrLessEquals(1, epsilon: .02),
          );
        }
      }
    });
  }
}
