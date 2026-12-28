import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui_example/main.dart';

void main() {
  testWidgets('the example stops and starts', (tester) async {
    await tester.pumpWidget(const Example());
    await tester.pumpAndSettle();
    expect(find.text('Running since 9:12'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Stopped'), findsOneWidget);
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Reminders')),
      isSemantics(hasToggledState: true, isToggled: false),
    );
  });
}
