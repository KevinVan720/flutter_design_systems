import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

// The hours a page lists come to the total over them.
void main() {
  test('the parts of a total come to its whole hours', () {
    int hours(List<int> parts) =>
        parts.fold(0, (sum, part) => sum + part) ~/ 60;
    // 20 minutes three times are one hour: rounded one by one they'd be none.
    expect(hours(wholeParts([20, 20, 20])), 1);
    // 40 minutes three times are two: one by one they'd be three.
    expect(hours(wholeParts([40, 40, 40])), 2);
    expect(wholeParts([4536, 3564, 960]), [76 * 60, 59 * 60, 16 * 60]);
    expect(wholeParts([]), isEmpty);
  });
}
