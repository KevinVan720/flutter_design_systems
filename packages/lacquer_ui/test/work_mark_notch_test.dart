// The seal of a finished piece of work and of a question is a small plate. Two
// corners cut square at a quarter of it leave a cross, so with a notched ornament
// it keeps the stepped cut, as every other seal has it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  // The tests' own letters are boxes: a "?" would cover the plate's corners.
  setUpAll(lacquerLoadFonts);

  Future<List<int>> seal(
    WidgetTester tester,
    LacquerStep step,
    RawWorkState state,
  ) async {
    final own = LacquerThemeData.light();
    final theme = own.copyWith(ornament: own.ornament.copyWith(step: step));
    final key = GlobalKey();
    await tester.pumpWidget(
      LacquerApp(
        key: UniqueKey(),
        theme: theme,
        darkTheme: theme,
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: LacquerWorkMark(state: state),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!.buffer.asUint8List().toList();
    }))!;
  }

  for (final state in [RawWorkState.needsYou, RawWorkState.done]) {
    testWidgets('${state.name} is no cross with a notch', (tester) async {
      final stepped = await seal(tester, LacquerStep.setback, state);
      expect(await seal(tester, LacquerStep.notch, state), stepped);
      // The bevel is a cut of its own at any size.
      expect(await seal(tester, LacquerStep.clip, state), isNot(stepped));
    });
  }
}
