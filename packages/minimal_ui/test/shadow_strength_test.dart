// One number for how strong the shadows are.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('the strength of the shadows in ${brightness.name} mode', () {
      final own = MinimalElevation.of(brightness);
      expect(own.withStrength(1), own);
      expect(own.withStrength(0), MinimalElevation.none);
      final half = own.withStrength(0.5), much = own.withStrength(100);
      for (final (full, now, most) in [
        (own.sm, half.sm, much.sm),
        (own.md, half.md, much.md),
        (own.lg, half.lg, much.lg),
      ]) {
        expect(now, hasLength(full.length));
        for (final (i, shadow) in full.indexed) {
          expect(now[i].color.a, closeTo(shadow.color.a / 2, 1e-9));
          expect(now[i].copyWith(color: shadow.color), shadow);
          expect(most[i].color.a, 1);
        }
      }
    });
  }
}
