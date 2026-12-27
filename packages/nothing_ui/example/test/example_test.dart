import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui_example/main.dart';

void main() {
  testWidgets('the example stops, starts and changes its figures', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    await tester.pumpAndSettle();
    final before = tester.widget<Text>(find.text('3:42')).style!.fontFamily;
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('Plain'));
    await tester.pumpAndSettle();
    final after = tester.widget<Text>(find.text('3:42')).style!.fontFamily;
    expect(after, isNot(before));
  });
}
