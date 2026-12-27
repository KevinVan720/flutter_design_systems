import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// In a menu of choices the one in force has its mark, is said to be checked,
/// and all the words begin in one column.
void main() {
  testWidgets('the choice in force is marked and said', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      TermApp(
        home: Center(
          child: TermMenu(
            anchorBuilder: (context, anchor) =>
                TermButton(label: const Text('sort'), onPressed: anchor.toggle),
            items: [
              for (final (name, on) in [('date', false), ('size', true)])
                TermMenuItem(label: Text(name), checked: on, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('sort'));
    await tester.pumpAndSettle();
    expect(find.text('•'), findsOne);
    expect(
      tester.getTopLeft(find.text('•')).dy,
      tester.getTopLeft(find.text('size')).dy,
    );
    expect(
      tester.getTopLeft(find.text('date')).dx,
      tester.getTopLeft(find.text('size')).dx,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('size')),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('date')),
      isSemantics(hasCheckedState: true, isChecked: false),
    );
    semantics.dispose();
  });
}
