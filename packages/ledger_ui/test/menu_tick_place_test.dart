// A menu keeps a column for the tick only where one of its items is ticked: a
// menu of commands stood its words 30 further in than its edge.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  Future<Rect> show(WidgetTester tester, String words, int? value) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: LedgerMenu<int>(
            items: const [
              LedgerMenuItem(value: 0, label: 'Pause'),
              LedgerMenuItem(value: 1, label: 'Hide'),
            ],
            value: value,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.getRect(find.text(words));
  }

  testWidgets('the words of a menu without a tick start at its inset', (
    tester,
  ) async {
    expect((await show(tester, 'Pause', null)).left, 16);
    expect((await show(tester, 'Hide', null)).left, 16);
  });

  testWidgets('beside a tick every item keeps its place', (tester) async {
    expect((await show(tester, 'Pause', 1)).left, 46);
    expect((await show(tester, 'Hide', 1)).left, 46);
  });
}
