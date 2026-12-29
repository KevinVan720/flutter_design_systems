// A ring round a square piece is square, one round a round piece is round, and
// none lies on the piece beside it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  for (final (radius, square) in [(0.0, true), (12.0, false)]) {
    testWidgets('round a corner of $radius', (tester) async {
      await show(
        tester,
        Padding(
          padding: const EdgeInsets.all(12),
          child: SpectrumSurface(
            key: const ValueKey('piece'),
            face: SpectrumFace(radius: radius, focus: true),
            child: const SizedBox(width: 80, height: 40),
          ),
        ),
      );
      final box = tester.getRect(find.byKey(const ValueKey('piece')));
      final ground = await pixel(tester, box.topLeft - const Offset(9.5, 9.5));
      // The last pixel of the ring, on the side.
      var out = 8.5;
      while (out > 0 &&
          await pixel(tester, box.centerLeft - Offset(out, 0)) == ground) {
        out--;
      }
      expect(out, greaterThan(0), reason: 'a ring outside');
      expect(
        await pixel(tester, box.topLeft - Offset(out, out)),
        square ? isNot(ground) : ground,
      );
    });
  }

  testWidgets('round a page it keeps off the open one', (tester) async {
    await show(
      tester,
      SpectrumPagination(page: 0, pageCount: 3, onChanged: (_) {}),
    );
    Finder page(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(SpectrumSurface),
    );
    final edge = tester.getRect(page('1')).centerRight - const Offset(.5, 0);
    final still = await pixel(tester, edge);
    do {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    } while (!tester.widget<SpectrumSurface>(page('2')).face.focus);
    expect(await pixel(tester, edge), still);
    // And has air between.
    expect(
      (await pixel(tester, edge + const Offset(2, 0))).a,
      0,
      reason: 'beside the open page',
    );
  });

  testWidgets('round a star it keeps off the next one', (tester) async {
    await show(tester, SpectrumRating(value: 3, onChanged: (_) {}));
    final star = tester.getRect(
      find
          .descendant(
            of: find.byType(SpectrumRating),
            matching: find.byType(SpectrumSurface),
          )
          .at(2),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    Future<double> at(double out) async =>
        (await pixel(tester, star.centerLeft - Offset(out, 0))).a;
    expect(await at(1), 1, reason: 'the ring');
    expect(await at(3), 0, reason: 'before the star beside it');
  });
}
