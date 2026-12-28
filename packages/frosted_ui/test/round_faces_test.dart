// A round face's rims, its light and its shade are drawn between boxes, and in
// a web build without WebAssembly nothing is clipped to an outline with a hole:
// the engine there drew a picture of each in every frame of a scroll.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/plain_web.dart';
import 'package:ui_core/ui_core.dart' show RawCornerStyle;

void main() {
  tearDown(() => frostedWithoutWasm = false);

  for (final brightness in Brightness.values) {
    for (final without in [true, false]) {
      testWidgets('${brightness.name}, '
          '${without ? 'without WebAssembly' : 'elsewhere'}', (tester) async {
        frostedWithoutWasm = without;
        await tester.pumpWidget(
          FrostedApp(
            theme: FrostedThemeData.opal(),
            darkTheme: FrostedThemeData.opal(Brightness.dark),
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 280,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FrostedCard(child: SizedBox(height: 80)),
                    const FrostedTextField(labelText: 'Name'),
                    FrostedButton(onPressed: () {}, child: const Text('Save')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final canvas = TestRecordingCanvas();
        for (final part in tester.renderObjectList<RenderCustomPaint>(
          find.byType(CustomPaint),
        )) {
          part.painter?.paint(canvas, part.size);
          part.foregroundPainter?.paint(canvas, part.size);
        }
        bool holed(Symbol member) => canvas.invocations.any(
          (call) => switch ((
            call.invocation.memberName,
            call.invocation.positionalArguments.firstOrNull,
          )) {
            (final name, final Path path) =>
              name == member && path.fillType == PathFillType.evenOdd,
            _ => false,
          },
        );
        expect(
          canvas.invocations.where(
            (call) => call.invocation.memberName == #drawDRRect,
          ),
          isNotEmpty,
        );
        expect(holed(#drawPath), isFalse);
        expect(holed(#clipPath), !without);
      });
    }
  }

  // An app's eased corners are plain round ones without WebAssembly, and eased
  // everywhere else.
  for (final without in [true, false]) {
    testWidgets('eased corners '
        '${without ? 'without WebAssembly' : 'elsewhere'}', (tester) async {
      frostedWithoutWasm = without;
      final scheme = FrostedThemeData.defaultShapeScheme;
      await tester.pumpWidget(
        FrostedApp(
          theme: FrostedThemeData.opal().copyWith(
            shapeScheme: scheme.copyWith(
              corners: scheme.corners.copyWith(
                style: RawCornerStyle.continuous,
              ),
            ),
          ),
          home: Center(
            child: SizedBox(
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FrostedCard(child: SizedBox(height: 80)),
                  const FrostedTextField(labelText: 'Name'),
                  FrostedButton(
                    style: const FrostedStyle(
                      shape: WidgetStatePropertyAll(
                        RoundedSuperellipseBorder(
                          borderRadius: BorderRadius.all(Radius.circular(9)),
                        ),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final canvas = TestRecordingCanvas();
      for (final part in tester.renderObjectList<RenderCustomPaint>(
        find.byType(CustomPaint),
      )) {
        part.painter?.paint(canvas, part.size);
        part.foregroundPainter?.paint(canvas, part.size);
      }
      final paths = canvas.invocations.where(
        (call) => call.invocation.positionalArguments.firstOrNull is Path,
      );
      expect(paths, without ? isEmpty : isNotEmpty);
      expect(find.byType(ClipPath), without ? findsNothing : findsWidgets);
    });
  }

  // The gap round a badge is cut, not painted, whichever way it is cut.
  for (final without in [true, false]) {
    testWidgets('the gap round a badge '
        '${without ? 'without WebAssembly' : 'elsewhere'}', (tester) async {
      frostedWithoutWasm = without;
      const under = Color(0xFF00FF00), over = Color(0xFF0000FF);
      await tester.pumpWidget(
        const FrostedApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: RepaintBoundary(
              child: ColoredBox(
                color: under,
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: FrostedBadge.dot(
                    label: 'New',
                    child: SizedBox.square(
                      dimension: 40,
                      child: ColoredBox(color: over),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find
            .ancestor(
              of: find.byType(FrostedBadge),
              matching: find.byType(RepaintBoundary),
            )
            .first,
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!;
      });
      Color at(int x, int y) {
        final i = (y * boundary.size.width.toInt() + x) * 4;
        return Color.fromARGB(
          bytes!.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      // Its middle stands 6 out of the corner less half of itself.
      final dot = tester.getRect(
        find.descendant(
          of: find.byType(FrostedBadge),
          matching: find.byType(DecoratedBox),
        ),
      );
      final place = dot.center - boundary.localToGlobal(Offset.zero);
      final gap = place.dx - dot.width / 2 - 1;
      expect(at(place.dx.round(), place.dy.round()), isNot(anyOf(under, over)));
      expect(at(gap.round(), place.dy.round()), under);
      expect(at(gap.round() - 4, place.dy.round() + 4), over);
      expect(find.byType(ClipPath), without ? findsNothing : findsOneWidget);
    });
  }
}
