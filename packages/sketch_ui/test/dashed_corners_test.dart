import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

// ignore: avoid_relative_lib_imports, the presets are code to copy.
import '../example/lib/presets/sketch_presets.dart';

// The paper of a dashed box as it is painted, in a steady hand.
class _Paper implements Canvas {
  final paths = <Path>[];

  @override
  void noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #drawPath) return;
    final paint = invocation.positionalArguments[1] as Paint;
    if (paint.style == PaintingStyle.fill) {
      paths.add(invocation.positionalArguments[0] as Path);
    }
  }
}

Path _paperOf(SketchThemeData theme) {
  final canvas = _Paper();
  SketchDashedBox(
    color: theme.colors.pencil,
    stroke: theme.stroke,
    roughness: 0,
    fill: theme.colors.surface,
    radii: theme.radiiFor(
      const RawCorners.all(RawCorner.medium),
      const Size(200, 100),
    ),
  ).paint(canvas, const Size(200, 100));
  return canvas.paths.single;
}

SketchDashedBox _dashed(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType<SketchDashedBox>()
    .single;

void main() {
  for (final preset in sketchPresets) {
    final theme = preset.style(preset.palette(Brightness.light));
    final corner = theme.shapes.corners.medium;

    test('${preset.name}: a dashed frame has the corners of a solid one', () {
      final paper = _paperOf(theme);
      final edge = theme.stroke;
      // Just inside the corner of the box: paper where the corner is square.
      for (final at in [
        Offset(edge + 1, edge + 1),
        Offset(199 - edge, edge + 1),
        Offset(199 - edge, 99 - edge),
        Offset(edge + 1, 99 - edge),
      ]) {
        expect(paper.contains(at), corner == 0, reason: 'at $at');
      }
      expect(paper.contains(const Offset(100, 50)), isTrue);
    });

    testWidgets('${preset.name}: a place for files has them', (tester) async {
      await tester.pumpWidget(
        SketchApp(
          theme: theme,
          home: Center(
            child: SizedBox(
              width: 320,
              child: SketchFileUpload(
                buttonLabel: const Text('Choose files'),
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(
        _dashed(tester).radii.resolve(TextDirection.ltr),
        BorderRadius.circular(corner),
      );
    });
  }

  testWidgets('the place a card is dropped in has them', (tester) async {
    final marker = sketchPresets.firstWhere((preset) => preset.id == 'marker');
    final theme = marker.style(marker.palette(Brightness.light));
    await tester.pumpWidget(
      SketchApp(
        theme: theme,
        home: SketchBoard<String>(
          labelOf: (card) => card,
          onMove: (_) {},
          columns: const [
            RawBoardColumn(id: 'open', label: 'Open', items: ['Map', 'Route']),
            RawBoardColumn(id: 'done', label: 'Done', items: ['Letter']),
          ],
          itemBuilder: (context, card) => Text(card),
        ),
      ),
    );
    final drag = await tester.startGesture(
      tester.getCenter(find.text('Map')),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveBy(const Offset(20, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await drag.moveBy(const Offset(20, 10));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      _dashed(tester).radii.resolve(TextDirection.ltr),
      BorderRadius.circular(theme.shapes.corners.medium),
    );
    await drag.up();
    await tester.pumpAndSettle();
  });
}
