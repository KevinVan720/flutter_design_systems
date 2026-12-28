// A stepped outline is drawn as the rectangles it is made of: any other outline a
// browser without WebAssembly draws again for each step of a scroll.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lacquer_ui/src/lacquer/paint.dart' show lacquerCutCorners;
import 'package:lacquer_ui/src/lacquer/steps.dart';

void main() {
  const box = Rect.fromLTWH(10, 10, 120, 80);
  const uneven = BorderRadius.only(
    topLeft: Radius.circular(12),
    topRight: Radius.elliptical(20, 8),
    bottomLeft: Radius.circular(6),
  );

  // What [draw] leaves on 140 by 100.
  Future<List<int>> drawn(void Function(Canvas canvas) draw) async {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder));
    final picture = recorder.endRecording();
    final image = await picture.toImage(140, 100);
    final bytes = (await image.toByteData())!.buffer.asUint8List();
    image.dispose();
    picture.dispose();
    return bytes;
  }

  for (final step in [LacquerStep.setback, LacquerStep.notch]) {
    for (final foot in [true, false]) {
      testWidgets('${step.name}${foot ? '' : ', no foot'}: filled and lined as '
          'its path is', (tester) async {
        final corners = lacquerCutCorners(box, uneven, step: step, foot: foot);
        final path = Path()..addPolygon(corners, true);
        final brass = Paint()..color = const Color(0xFF806020);
        await tester.runAsync(() async {
          expect(
            await drawn((canvas) {
              for (final rect in lacquerFillRects(corners)!) {
                canvas.drawRect(rect, brass);
              }
            }),
            await drawn((canvas) => canvas.drawPath(path, brass)),
          );
          expect(
            await drawn((canvas) {
              for (final rect in lacquerLineRects(corners, 2, closed: true)!) {
                canvas.drawRect(rect, brass);
              }
            }),
            await drawn(
              (canvas) => canvas.drawPath(
                path,
                Paint()
                  ..color = brass.color
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2,
              ),
            ),
          );
        });
      });
    }
  }

  test('an outline that slants stays a path', () {
    final corners = lacquerCutCorners(box, uneven, step: LacquerStep.clip);
    expect(lacquerFillRects(corners), isNull);
    expect(lacquerLineRects(corners, 1, closed: true), isNull);
  });

  for (final ornament in LacquerCardOrnament.values) {
    testWidgets('a ${ornament.name} card draws no outline as wide as itself', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          home: Center(
            child: SizedBox(
              width: 420,
              child: LacquerCard(
                ornament: ornament,
                child: const SizedBox(height: 160),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final paint = find
          .descendant(
            of: find.byType(LacquerCard),
            matching: find.byType(CustomPaint),
          )
          .first;
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(paint)
          .painter!
          .paint(canvas, tester.getSize(paint));
      final calls = [for (final c in canvas.invocations) c.invocation];
      expect(calls.where((c) => c.memberName == #drawRect), isNotEmpty);
      for (final call in calls.where((c) => c.memberName == #drawPath)) {
        final path = call.positionalArguments.first as Path;
        expect(path.getBounds().width, lessThan(400));
      }
    });
  }
}
