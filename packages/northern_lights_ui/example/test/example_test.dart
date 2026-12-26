import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui_example/main.dart';

void main() {
  testWidgets('the example starts, stops and changes its light', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Recording time'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Stopped'), findsOneWidget);
    await tester.tap(find.text('Plain'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(AuroraTheme.of(tester.element(find.text('Notes'))).effects.light, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
