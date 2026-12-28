import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

/// A meter's legend stands on the edges of its bar.
void main() {
  for (final width in [300.0, 480.0]) {
    testWidgets('the legend begins and ends with the bar at $width', (
      tester,
    ) async {
      await tester.pumpWidget(
        StudioApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: SizedBox(
              width: width,
              child: const StudioMeter.parts([
                RawMeterPart('Field guide', 73),
                RawMeterPart('Workshops', 21),
              ], label: Text('This week')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final meter = tester.getRect(find.byType(StudioMeter));
      // The lamp is 16 wide, 8 before its name.
      expect(
        tester.getRect(find.text('Field guide')).left - meter.left,
        closeTo(24, .1),
      );
      final last = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => tester.getRect(find.byWidget(text)).right)
          .reduce((a, b) => a > b ? a : b);
      expect(last, closeTo(meter.right, .1));
    });
  }
}
