// A popover may end where its control does, in both reading directions.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('a popover starts where its control does, or ends there', (
    tester,
  ) async {
    const held = SizedBox(height: 60, width: double.infinity, child: Text('1'));

    // How far what it holds stands in from the control's start and from its end.
    Future<(double, double)> open(TextDirection direction, bool end) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'EUR',
          key: UniqueKey(),
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: LedgerPopover(
                semanticLabel: 'Filters',
                alignEnd: end,
                anchor: (context, anchor) => LedgerButton(
                  const Text('Filters'),
                  onPressed: anchor.toggle,
                ),
                child: held,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(LedgerButton));
      await tester.pumpAndSettle();
      final key = tester.getRect(find.byType(LedgerButton));
      final box = tester.getRect(find.byWidget(held));
      final (left, right) = (box.left - key.left, key.right - box.right);
      return direction == TextDirection.ltr ? (left, right) : (right, left);
    }

    for (final direction in TextDirection.values) {
      final (start, past) = await open(direction, false);
      expect(start, inInclusiveRange(0, 40));
      expect(past, lessThan(0));
      final (before, end) = await open(direction, true);
      expect(end, moreOrLessEquals(start, epsilon: .5));
      expect(before, lessThan(0));
    }
  });
}
