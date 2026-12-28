import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ten pages in a phone's dialog: their dots and the two keys share the line.
void main() {
  testWidgets('the dots of many pages keep between the two keys', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        home: Center(
          child: SizedBox(
            width: 322,
            child: CyberdeckCarousel(
              itemCount: 10,
              itemBuilder: (_, i) => Center(child: Text('$i')),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final keys = [
      for (final key in find.byType(CyberdeckIconButton).evaluate())
        tester.getRect(find.byElementPredicate((e) => e == key)),
    ];
    final dots = tester.getRect(find.byType(CyberdeckPageDots));
    expect(dots.left, greaterThanOrEqualTo(keys.first.right));
    expect(dots.right, lessThanOrEqualTo(keys.last.left));
  });
}
