// A checkbox stays a box with every corner scale: its cut is at most a quarter
// of its side.
import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a checkbox with a deep cut is still a box', (tester) async {
    final own = CyberdeckThemeData.dark();
    for (final (extraSmall, cut) in [(4.0, 4.0), (15.0, 22 / 4)]) {
      await tester.pumpWidget(
        CyberdeckApp(
          theme: own.copyWith(
            shapeScheme: own.shapeScheme.copyWith(
              corners: own.shapeScheme.corners.copyWith(extraSmall: extraSmall),
            ),
          ),
          home: const Center(
            child: CyberdeckCheckIndicator(value: true, states: {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box = tester.getSize(find.byType(CyberdeckCheckIndicator));
      expect(box.shortestSide, greaterThanOrEqualTo(22));
      final outline = tester
          .widget<CyberdeckSurface>(find.byType(CyberdeckSurface))
          .border
          .getOuterPath(Offset.zero & const Size.square(22));
      // The cut begins on the top edge as far in as it is deep.
      expect(outline.contains(Offset(22 - cut - .5, .2)), isTrue);
      expect(outline.contains(Offset(22 - cut + .5, .2)), isFalse);
    }
  });
}
