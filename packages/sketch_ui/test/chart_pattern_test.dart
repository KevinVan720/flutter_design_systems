// A chart's series are filled in the theme's pattern, as a progress bar and a tag are, and each can be told from the others
// without its colour. They were hatched whatever the theme said.

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

const _ink = Color(0xFF1A4FBF);
const _names = ['Books', 'Music', 'Films', 'Games', 'Trips', 'Food'];

final _shot = GlobalKey();

void main() {
  for (final pattern in SketchHatchPattern.values) {
    testWidgets('six series of one colour in ${pattern.name}', (tester) async {
      await _show(
        tester,
        pattern,
        SketchMeter.parts([
          for (final name in _names) RawMeterPart(name, 4, color: _ink),
        ], label: const Text('Disk')),
      );
      final page = await _page(tester);
      // The box before each name in the legend.
      final boxes = find.descendant(
        of: find.byType(SketchMeter),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 14 && w.height == 14,
        ),
      );
      expect(boxes, findsNWidgets(_names.length));
      final marks = [
        for (var i = 0; i < _names.length; i++)
          page.cut(tester.getRect(boxes.at(i))),
      ];
      for (var a = 0; a < marks.length; a++) {
        for (var b = 0; b < a; b++) {
          expect(
            _apart(marks[a], marks[b]),
            greaterThan(.08),
            reason: '${_names[a]} and ${_names[b]}',
          );
        }
      }
    });
  }

  final charts = <String, Widget>{
    'a bar chart': const SketchBarChart(
      semanticLabel: 'Books',
      categories: ['Sep', 'Oct'],
      series: [
        SketchChartSeries(
          label: 'Books',
          points: [SketchChartPoint(0, 3), SketchChartPoint(1, 5)],
        ),
      ],
    ),
    'an area chart': const SketchAreaChart(
      semanticLabel: 'Books',
      categories: ['Sep', 'Oct'],
      series: [
        SketchChartSeries(
          label: 'Books',
          points: [SketchChartPoint(0, 3), SketchChartPoint(1, 5)],
        ),
      ],
    ),
    'a pie chart': const SketchPieChart(
      semanticLabel: 'Books',
      slices: [
        SketchPieSlice(label: 'Books', value: 3),
        SketchPieSlice(label: 'Music', value: 2),
      ],
    ),
  };
  for (final MapEntry(key: name, value: chart) in charts.entries) {
    testWidgets('$name takes the pattern of the theme', (tester) async {
      Future<Uint8List> drawn(SketchHatchPattern pattern) async {
        await _show(tester, pattern, chart);
        return (await _page(tester)).pixels;
      }

      final hatched = await drawn(SketchHatchPattern.hachure);
      for (final pattern in SketchHatchPattern.values.skip(1)) {
        expect(
          listEquals(await drawn(pattern), hatched),
          isFalse,
          reason: pattern.name,
        );
      }
    });
  }
}

Future<void> _show(
  WidgetTester tester,
  SketchHatchPattern pattern,
  Widget child,
) async {
  final theme = SketchThemeData.light();
  await tester.pumpWidget(
    SketchApp(
      key: ValueKey(pattern),
      debugShowCheckedModeBanner: false,
      theme: theme.copyWith(
        effects: theme.effects.copyWith(hatch: SketchHatch(pattern: pattern)),
      ),
      home: RepaintBoundary(
        key: _shot,
        child: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Page {
  _Page(this.pixels, this.width);

  static const scale = 3;

  final Uint8List pixels;
  final int width;

  /// How much ink lies on each pixel of [rect]: the page has no paper.
  List<int> cut(Rect rect) => [
    for (var y = 0; y < (rect.height * scale).round(); y++)
      for (var x = 0; x < (rect.width * scale).round(); x++)
        pixels[(((rect.top * scale).round() + y) * width +
                    (rect.left * scale).round() +
                    x) *
                4 +
            3],
  ];
}

Future<_Page> _page(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: _Page.scale.toDouble());
    final bytes = (await image.toByteData())!;
    final page = _Page(bytes.buffer.asUint8List(), image.width);
    image.dispose();
    return page;
  }))!;
}

/// How far two marks differ: the mean difference of a pixel, 0 to 1.
double _apart(List<int> a, List<int> b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum / a.length / 255;
}
