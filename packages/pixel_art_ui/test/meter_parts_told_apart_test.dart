// The parts of a PixelMeter.parts can be told apart where the palette has fewer inks than the meter has parts: the first of
// an ink is whole, the next are drawn in a dither. They were one row of blocks, with one swatch five times under it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

const _names = ['Photos', 'Videos', 'Music', 'Books', 'Mail'];

final _shot = GlobalKey();

void main() {
  for (final brightness in Brightness.values) {
    final own = brightness == Brightness.dark
        ? PixelColors.dark()
        : PixelColors.light();

    testWidgets('five parts of one ink are five patterns, ${brightness.name}', (
      tester,
    ) async {
      final ink = own.fill;
      final swatches = await _swatches(
        tester,
        own.copyWith(success: ink, warning: ink, info: ink, danger: ink),
      );
      for (var a = 0; a < swatches.length; a++) {
        for (var b = 0; b < a; b++) {
          expect(
            swatches[a],
            isNot(swatches[b]),
            reason: '${_names[a]} and ${_names[b]}',
          );
        }
      }
    });

    testWidgets("in the look's own palette every part is whole, "
        '${brightness.name}', (tester) async {
      for (final swatch in await _swatches(tester, own)) {
        expect(swatch.toSet(), hasLength(1));
      }
    });
  }
}

/// The inside of each part's swatch in the legend, an art pixel an entry.
Future<List<List<int>>> _swatches(
  WidgetTester tester,
  PixelColors colors,
) async {
  await tester.pumpWidget(
    PixelApp(
      debugShowCheckedModeBanner: false,
      theme: PixelThemeData(colors: colors),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: SizedBox(
            width: 370,
            child: PixelMeter.parts([
              for (final (i, name) in _names.indexed)
                RawMeterPart(name, 5.0 - i / 2),
            ], semanticLabel: 'Storage'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (ByteData data, int width) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (bytes, width);
  }))!;
  final origin = box.localToGlobal(Offset.zero);
  final marks = find.byWidgetPredicate(
    (w) => w is PixelPaint && w.size == (7, 7),
  );
  expect(marks, findsNWidgets(_names.length));
  return [
    for (var i = 0; i < _names.length; i++)
      () {
        final rect = tester.getRect(marks.at(i)).shift(-origin);
        final unit = rect.width / 7;
        return [
          for (var y = 1; y < 6; y++)
            for (var x = 1; x < 6; x++)
              data.getUint32(
                ((rect.top + (y + .5) * unit).floor() * width +
                        (rect.left + (x + .5) * unit).floor()) *
                    4,
              ),
        ];
      }(),
  ];
}
