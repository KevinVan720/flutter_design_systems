import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui_example/main.dart';

void main() {
  testWidgets('the example goes to its settings and changes one', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    await tester.pumpAndSettle();
    expect(find.text('Proof the studio map'), findsOneWidget);
    await tester.tap(find.text('20 hours this week'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stays'));
    await tester.pumpAndSettle();
    final theme = HyperTheme.of(tester.element(find.text('Stays')));
    expect(theme.feel.give, HyperGive.none);
  });
}
