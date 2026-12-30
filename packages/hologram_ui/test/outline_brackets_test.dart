// HologramEffects.outline: how much of a part's outline stands between its corners,
// down to a bracket at each. The corners stay whatever it is; a chip, a tick box and
// the main action keep their whole line, and the keyboard's focus its bar.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

const _shot = ValueKey('shot');
const _part = ValueKey('part');
const _size = Size(200, 80);

/// How strongly the picture is lit at a point of the part: its opacity, or on
/// what lies on a ground of its own one of its colours.
typedef _Lit = double Function(double x, double y);

Future<_Lit> _show(
  WidgetTester tester,
  HologramEffects effects, {
  HologramSurfaceKind kind = HologramSurfaceKind.plane,
  Set<WidgetState> states = const {},
  Widget? part,
  int channel = 3,
}) async {
  final theme = HologramThemeData.dark().copyWith(effects: effects);
  await tester.pumpWidget(
    HologramApp(
      theme: theme,
      darkTheme: theme,
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child:
              part ??
              HologramSurface(
                key: _part,
                kind: kind,
                states: states,
                radius: 2,
                child: SizedBox.fromSize(size: _size),
              ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final (bytes, width) = (await tester.runAsync<(ByteData, int)>(() async {
    final image = await box.toImage();
    final data = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (data, width);
  }))!;
  return (double x, double y) =>
      bytes.getUint8((y.floor() * width + x.floor()) * 4 + channel) / 255;
}

void main() {
  setUpAll(loadSora);
  const bare = HologramEffects(fill: 0, rise: 0);
  const brackets = HologramEffects(fill: 0, rise: 0, outline: 0);
  final middle = _size.width / 2, foot = _size.height - 1;

  for (final kind in [
    HologramSurfaceKind.plane,
    HologramSurfaceKind.control,
    HologramSurfaceKind.float,
  ]) {
    testWidgets('a ${kind.name} in brackets', (tester) async {
      final whole = await _show(tester, bare, kind: kind);
      final cut = await _show(tester, brackets, kind: kind);
      final half = await _show(tester, bare.copyWith(outline: .5), kind: kind);
      // Along the top, the foot and a side: the corner, then the middle.
      for (final (corner, between) in [
        (const Offset(8, 0), Offset(middle, 0)),
        (Offset(8, foot), Offset(middle, foot)),
        (const Offset(0, 8), Offset(0, _size.height / 2)),
      ]) {
        final line = whole(corner.dx, corner.dy);
        expect(line, greaterThan(.2));
        expect(cut(corner.dx, corner.dy), closeTo(line, .02));
        expect(whole(between.dx, between.dy), closeTo(line, .02));
        // What a raised part blanks behind it is no line.
        final ground = cut(middle, _size.height / 2);
        if (kind != HologramSurfaceKind.float) {
          expect(cut(between.dx, between.dy), closeTo(ground, .02));
          expect(half(between.dx, between.dy), closeTo(line / 2, .04));
        }
      }
    });
  }

  for (final kind in [
    HologramSurfaceKind.chip,
    HologramSurfaceKind.box,
    HologramSurfaceKind.primary,
  ]) {
    testWidgets('a ${kind.name} keeps its whole outline', (tester) async {
      final whole = await _show(tester, bare, kind: kind);
      final cut = await _show(tester, brackets, kind: kind);
      expect(cut(middle, 0), whole(middle, 0));
    });
  }

  testWidgets('a chip keeps its whole outline before it is chosen', (
    tester,
  ) async {
    Future<_Lit> chip(HologramEffects effects) => _show(
      tester,
      effects,
      part: UnconstrainedBox(
        child: HologramChip(label: const Text('Planning'), onSelected: (_) {}),
      ),
    );
    final whole = await chip(bare);
    final top = tester
        .getRect(find.byType(HologramSurface))
        .shift(-tester.getTopLeft(find.byKey(_shot)))
        .topCenter;
    final cut = await chip(brackets);
    expect(whole(top.dx, top.dy), greaterThan(.2));
    expect(cut(top.dx, top.dy), whole(top.dx, top.dy));
  });

  for (final (name, part, words) in [
    (
      'the chosen half of a segmented control',
      HologramSegmentedButton<int>(
        options: const [
          HologramToggleOption(value: 0, label: 'Chat'),
          HologramToggleOption(value: 1, label: 'About'),
        ],
        value: 0,
        onChanged: (_) {},
      ),
      'Chat',
    ),
    (
      "a menu's row under the pointer",
      const SizedBox(
        width: 200,
        child: HologramMenuRow(
          label: Text('Rename'),
          states: {WidgetState.hovered},
        ),
      ),
      'Rename',
    ),
  ]) {
    testWidgets('$name has its light and no brackets of its own', (
      tester,
    ) async {
      final key = find
          .ancestor(
            of: find.text(words),
            matching: find.byType(HologramSurface),
          )
          .first;
      Future<(_Lit, Rect)> lit(HologramEffects effects) async {
        final at = await _show(
          tester,
          effects,
          part: UnconstrainedBox(child: part),
        );
        final origin = tester.getTopLeft(find.byKey(_shot));
        return (at, tester.getRect(key).shift(-origin));
      }

      // On the line, just past the round of a corner, against the light inside it.
      double line(_Lit at, Rect r) =>
          at(r.left + 9, r.top) - at(r.left + 9, r.top + 3);
      final (whole, own) = await lit(const HologramEffects(rise: 0));
      expect(line(whole, own), greaterThan(.03));
      final (cut, place) = await lit(
        const HologramEffects(rise: 0, outline: 0),
      );
      expect(line(cut, place), closeTo(0, .01));
      expect(cut(place.left + 9, place.top + 3), greaterThan(.03));
    });
  }

  for (final kind in [HologramSurfaceKind.float, HologramSurfaceKind.sheet]) {
    testWidgets('a ${kind.name} keeps a thin line between its brackets', (
      tester,
    ) async {
      final lit = await _show(tester, brackets, kind: kind, channel: 1);
      final ground = lit(middle, _size.height / 2);
      final corner = lit(8, 0) - ground, between = lit(middle, 0) - ground;
      expect(between, greaterThan(.05));
      expect(between, lessThan(corner / 2));
    });
  }

  testWidgets("a sheet's brackets at the window's edge lie past it", (
    tester,
  ) async {
    final theme = HologramThemeData.dark().copyWith(effects: brackets);
    await tester.pumpWidget(
      HologramApp(
        theme: theme,
        darkTheme: theme,
        home: Builder(
          builder: (context) => HologramButton(
            onPressed: () => showHologramBottomSheet<void>(
              context: context,
              dialogFrom: null,
              builder: (_) => const Text('Words'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final sheet = find.byWidgetPredicate(
      (w) => w is HologramSurface && w.kind == HologramSurfaceKind.sheet,
    );
    final window = tester.view.physicalSize / tester.view.devicePixelRatio;
    // An arm is 16 long on a panel of this size.
    expect(tester.getRect(sheet).bottom - window.height, greaterThan(15));
  });

  testWidgets('focus burns the bottom edge between two brackets', (
    tester,
  ) async {
    final lit = await _show(
      tester,
      brackets,
      kind: HologramSurfaceKind.control,
      states: {WidgetState.focused},
    );
    expect(lit(middle, foot), greaterThan(.8));
  });

  test('effects keep it as they are copied and on their way to others', () {
    expect(brackets, isNot(bare));
    expect(brackets.copyWith(raster: 2).outline, 0);
    expect(HologramEffects.lerp(bare, brackets, .5).outline, .5);
  });
}
