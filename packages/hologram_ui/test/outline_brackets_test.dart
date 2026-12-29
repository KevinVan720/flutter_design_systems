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

/// How strongly the picture is lit at a point of the part.
typedef _Lit = double Function(double x, double y);

Future<_Lit> _show(
  WidgetTester tester,
  HologramEffects effects, {
  HologramSurfaceKind kind = HologramSurfaceKind.plane,
  Set<WidgetState> states = const {},
  Widget? part,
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
      bytes.getUint8((y.floor() * width + x.floor()) * 4 + 3) / 255;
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
