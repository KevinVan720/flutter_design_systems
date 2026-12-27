import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui_example/main.dart';

void main() {
  testWidgets('the example goes to its settings and changes one', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    await tester.pumpAndSettle();
    expect(find.text('Proof the studio map'), findsOneWidget);
    await tester.tap(find.text('20 hours this week'));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('Reminders')).dy;
    await tester.tap(find.byType(OneSwitch).last);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Reminders')).dy, lessThan(before));
  });
}
