// A focused key in a group of keys takes the tint over its slice of the
// piece: out to the piece's own outline at its end, square at the groove,
// measured off the pixels. The colours of the plastic run on under the tint,
// so the corners are read as an area, not at one point: how much one point
// changes hangs on the band that crosses it.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

final _root = GlobalKey();
const _dpr = 2.0;

Future<List<int> Function(Offset)> _grab(WidgetTester tester, Rect r) async {
  final layer =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_root)).debugLayer!
          as OffsetLayer;
  final image = (await tester.runAsync(
    () => layer.toImage(r, pixelRatio: _dpr),
  ))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final w = image.width;
  final h = image.height;
  final rgba = Uint8List.fromList(data.buffer.asUint8List());
  image.dispose();
  // The sRGB channels at a logical point.
  return (p) {
    final x = ((p.dx - r.left) * _dpr).floor().clamp(0, w - 1);
    final y = ((p.dy - r.top) * _dpr).floor().clamp(0, h - 1);
    final i = (y * w + x) * 4;
    return [rgba[i], rgba[i + 1], rgba[i + 2]];
  };
}

/// The largest change of a channel between [a] and [b], 0 to 255: the face's
/// share of the tint is faint, a shift of hue more than of light.
int _change(List<int> a, List<int> b) =>
    [for (var i = 0; i < 3; i++) (a[i] - b[i]).abs()].reduce(math.max);

void main() {
  for (final brightness in Brightness.values) {
    final field = brightness == Brightness.dark ? 'night' : 'day';
    testWidgets('a focused key tints its slice up to the groove by $field', (
      tester,
    ) async {
      expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
      tester.view
        ..physicalSize = const Size(600, 300)
        ..devicePixelRatio = _dpr;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _root,
          child: PolariscopeApp(
            brightness: brightness,
            home: Center(
              child: PolariscopeButtonGroup(
                items: [
                  PolariscopeButtonGroupItem(label: 'Copy', onPressed: () {}),
                  PolariscopeButtonGroupItem(label: 'Paste', onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final g = tester.getRect(find.byType(PolariscopeButtonGroup));
      final area = g.inflate(4);
      // Every pixel of [r]: how much the focus changes it.
      List<int> changes(
        List<int> Function(Offset) lit,
        List<int> Function(Offset) rest,
        Rect r,
      ) => [
        for (var y = r.top + 0.25; y < r.bottom; y += 1 / _dpr)
          for (var x = r.left + 0.25; x < r.right; x += 1 / _dpr)
            _change(lit(Offset(x, y)), rest(Offset(x, y))),
      ];
      final rest = await _grab(tester, area);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final lit = await _grab(tester, area);
      // Beside the groove between the two keys: at the middle, and in the
      // corners the groove makes with the piece's top and bottom edges. A
      // key's own corner of 14 would leave those clear.
      final groove = g.left + g.width / 2;
      const side = 6.0;
      for (final (place, top) in [
        ('at the middle', g.center.dy - side / 2),
        ('in the corner over the groove', g.top + 1),
        ('in the corner under the groove', g.bottom - 1 - side),
      ]) {
        final own = Rect.fromLTWH(groove - 1 - side, top, side, side);
        final next = Rect.fromLTWH(groove + 1, top, side, side);
        expect(
          changes(lit, rest, own).reduce(math.min),
          greaterThan(2),
          reason: '$field: the tint fills the key $place',
        );
        expect(
          changes(lit, rest, next).reduce(math.max),
          lessThan(2),
          reason: '$field: the key beside it takes none $place',
        );
      }
    });
  }
}
