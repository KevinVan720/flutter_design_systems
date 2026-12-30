import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

/// The keys of a time picker sit in sockets, each 2.5 past its key: the sockets
/// stand apart, and end where the wheels' well does.
void main() {
  const socket = 2.5;

  for (final width in [402.0, 1000.0]) {
    testWidgets('AM and PM stand apart under the wheels at ${width.round()}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        KeycapApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: KeycapTimePicker(
                value: const RawTimeOfDay(hour: 9, minute: 30),
                onChanged: (_) {},
                labelText: 'Reminder',
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(KeycapTimePicker));
      await tester.pumpAndSettle();
      Rect keyOf(String legend) => tester.getRect(
        find
            .ancestor(of: find.text(legend), matching: find.byType(KeycapCap))
            .first,
      );
      final (am, pm, done) = (keyOf('AM'), keyOf('PM'), keyOf('Done'));
      expect(pm.left - am.right - 2 * socket, greaterThanOrEqualTo(2));
      final wheels = tester.getRect(find.byType(KeycapWheelPicker));
      for (final (left, right) in [
        (am.left, pm.right),
        (done.left, done.right),
      ]) {
        expect(left - socket, moreOrLessEquals(wheels.left, epsilon: .6));
        expect(right + socket, moreOrLessEquals(wheels.right, epsilon: .6));
      }
    });
  }
}
