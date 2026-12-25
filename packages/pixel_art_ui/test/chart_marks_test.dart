// Series read apart without their colours: in one colour, each has a mark of its own in a scatter and a line chart and
// a dither of its own in an area chart, and the legend shows it. An app's selection colour is used as given.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _names = ['Moss', 'Fern', 'Lichen'];

/// What stands before each name of the legend, as pixels.
Future<List<ByteData>> _keys(WidgetTester tester, Widget chart) async {
  final boundary = GlobalKey();
  await tester.pumpWidget(
    host(
      RepaintBoundary(
        key: boundary,
        child: Builder(
          builder: (context) =>
              SizedBox(width: PixelGrid.of(context).art(170), child: chart),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = render.localToGlobal(Offset.zero);
  final found = <ByteData>[];
  for (final name in _names) {
    final row = find.ancestor(of: find.text(name), matching: find.byType(Row));
    final key = find.descendant(
      of: row.first,
      matching: find.byType(PixelPaint),
    );
    final rect = tester.getRect(key.first).shift(-origin);
    await tester.runAsync(() async {
      final layer = render.debugLayer! as OffsetLayer;
      final image = await layer.toImage(rect);
      found.add((await image.toByteData())!);
      image.dispose();
    });
  }
  return found;
}

void main() {
  setUpAll(pixelLoadFonts);
  tearDown(debugPixelDisposeTiles);

  final one = PixelColors.day().fill;
  final charts = <String, Widget>{
    'a scatter chart': PixelScatterChart(
      semanticLabel: 'Plants',
      series: [
        for (final (i, name) in _names.indexed)
          PixelScatterSeries(name, [
            (1, 2.0 + i),
            (2, 3.0 + i),
            (4, 1.0 + i),
          ], ramp: one),
      ],
    ),
    'a line chart': PixelLineChart(
      semanticLabel: 'Plants',
      labels: const ['Mon', 'Tue', 'Wed'],
      series: [
        for (final (i, name) in _names.indexed)
          PixelChartSeries(name, [2.0 + i, 3.0 + i, 1.0 + i], ramp: one),
      ],
    ),
    'an area chart': PixelAreaChart(
      semanticLabel: 'Plants',
      labels: const ['Mon', 'Tue', 'Wed'],
      series: [
        for (final (i, name) in _names.indexed)
          PixelChartSeries(name, [2.0 + i, 3.0 + i, 1.0 + i], ramp: one),
      ],
    ),
  };
  charts.forEach((name, chart) {
    testWidgets('$name in one colour names each series by its own mark', (
      tester,
    ) async {
      final keys = await _keys(tester, chart);
      for (var a = 0; a < keys.length; a++) {
        for (var b = a + 1; b < keys.length; b++) {
          expect(
            keys[a].buffer.asUint8List(),
            isNot(keys[b].buffer.asUint8List()),
            reason: '${_names[a]} and ${_names[b]}',
          );
        }
      }
    });
  });

  testWidgets("an app's selection colour is used as given", (tester) async {
    const own = Color(0xFFC09020);
    late Color marked;
    await tester.pumpWidget(
      PixelTheme(
        data: PixelThemeData(
          colors: PixelColors.night().copyWith(selection: own),
        ),
        child: Builder(
          builder: (context) {
            marked = DefaultSelectionStyle.of(context).selectionColor!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(marked, own);
  });
}
