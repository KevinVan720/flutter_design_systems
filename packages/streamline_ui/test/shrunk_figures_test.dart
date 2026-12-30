// Figures that are drawn smaller to fit stand in the middle of their window, as whole ones do.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

const _pixels = 4;
final _picture = GlobalKey();

// How far under the middle of [window] its lit figures stand, read from what is
// drawn.
Future<double> _low(WidgetTester tester, Finder window) async {
  final box = tester.getRect(window);
  final from = tester.getTopLeft(find.byKey(_picture));
  late ByteData data;
  late int width;
  await tester.runAsync(() async {
    final boundary =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _pixels.toDouble());
    width = image.width;
    data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
  });
  // Clear of the bezel and of the light along the glass.
  final glass = box.shift(-from).deflate(7);
  int? first, last;
  for (var y = (glass.top * _pixels).ceil(); y < glass.bottom * _pixels; y++) {
    for (
      var x = (glass.left * _pixels).ceil();
      x < glass.right * _pixels;
      x++
    ) {
      if (data.getUint8((y * width + x) * 4) < 170) continue;
      first ??= y;
      last = y;
      break;
    }
  }
  expect(first, isNotNull, reason: 'no lit figure');
  return (first! + last! + 1) / 2 / _pixels - (box.center.dy - from.dy);
}

void main() {
  setUpAll(streamlineLoadFonts);

  final window = find.byType(StreamlineReadout);
  // Half a pixel, and one where the letters are twice as large.
  Matcher inTheMiddle(double textScale) => closeTo(0, textScale / 2);

  for (final night in [false, true]) {
    for (final textScale in [1.0, 2.0]) {
      final mode = '${night ? 'dark' : 'light'}, ${textScale.round()}00 %';

      Future<void> show(WidgetTester tester, Widget child) async {
        await tester.pumpWidget(
          host(
            RepaintBoundary(key: _picture, child: child),
            night: night,
            textScale: textScale,
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('alone, whole and shrunk: $mode', (tester) async {
        double? height;
        for (final width in [520.0, 150.0]) {
          await show(
            tester,
            SizedBox(
              width: width,
              child: const StreamlineStat(label: 'Seats', value: '88888888'),
            ),
          );
          expect(
            await _low(tester, window),
            inTheMiddle(textScale),
            reason: '$width',
          );
          // Its window is as high as a whole figure's.
          final own = tester.getSize(window).height;
          expect(own, height ??= own);
        }
      });

      testWidgets('two in one size: $mode', (tester) async {
        await show(
          tester,
          const SizedBox(
            width: 340,
            child: StreamlineStatGroup(
              child: Row(
                children: [
                  Expanded(
                    child: StreamlineStat(label: 'A', value: '88'),
                  ),
                  Expanded(
                    child: StreamlineStat(label: 'B', value: '8888888888'),
                  ),
                ],
              ),
            ),
          ),
        );
        for (final each in [window.first, window.last]) {
          expect(await _low(tester, each), inTheMiddle(textScale));
        }
      });

      testWidgets('in a FittedBox of an app: $mode', (tester) async {
        await show(
          tester,
          const SizedBox(
            width: 120,
            child: StreamlineReadout(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('88888888888'),
              ),
            ),
          ),
        );
        expect(await _low(tester, window), inTheMiddle(textScale));
      });
    }
  }
}
