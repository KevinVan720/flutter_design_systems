// A ring round a square piece is square, and one round a round piece is round.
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
}
