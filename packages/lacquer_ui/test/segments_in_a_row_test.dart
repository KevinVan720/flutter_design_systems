// In a row, which leaves it any width, a segmented button is as wide as its
// segments and keeps them on one line, whatever fractions their words measure.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

void main() {
  for (final size in [13.0, 13.3, 14.7]) {
    testWidgets('segments stay side by side in a row, words at $size', (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          home: LacquerScreen(
            body: Row(
              children: [
                LacquerSegmentedButton<int>(
                  segments: const [
                    LacquerSegment(value: 0, label: Text('Board')),
                    LacquerSegment(value: 1, label: Text('List')),
                    LacquerSegment(value: 2, label: Text('Calendar')),
                  ],
                  value: 0,
                  onChanged: (_) {},
                  style: LacquerStyle(
                    textStyle: WidgetStatePropertyAll(
                      TextStyle(fontSize: size, letterSpacing: .13),
                    ),
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      final board = tester.getRect(find.text('Board'));
      final list = tester.getRect(find.text('List'));
      final calendar = tester.getRect(find.text('Calendar'));
      expect(list.center.dy, moreOrLessEquals(board.center.dy, epsilon: 1));
      expect(calendar.center.dy, moreOrLessEquals(board.center.dy, epsilon: 1));
      expect(list.left, greaterThan(board.right));
      expect(calendar.left, greaterThan(list.right));
    });
  }
}
