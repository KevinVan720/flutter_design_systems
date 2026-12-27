import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// Trailing words that don't fit beside the title go to the bottom line; where
/// they are longer than that line too they are cut, and heard whole.
void main() {
  testWidgets('trailing words longer than the pane stay inside it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 180,
            child: TermPane(
              title: Text('Plan de hoy'),
              trailing: Text('1 de 4 tareas completadas'),
              child: Text('...'),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final pane = tester.getRect(find.byType(TermPane));
    final words = tester.getRect(find.textContaining('1 de 4'));
    expect(words.left, greaterThanOrEqualTo(pane.left));
    expect(words.right, lessThanOrEqualTo(pane.right));
    expect(find.bySemanticsLabel('1 de 4 tareas completadas'), findsOne);
    handle.dispose();
  });
}
