// A fold whose title is more than words is still named by it.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('a fold whose title is more than words says them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MinimalApp(
        home: Center(
          child: MinimalDisclosure(
            title: Row(children: [Text('Thought for 4 s')]),
            child: Text('steps'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final fold = find.semantics.byPredicate((node) {
      final data = node.getSemanticsData();
      return !node.isMergedIntoParent && data.hasAction(SemanticsAction.tap);
    });
    expect(fold, findsOne);
    expect(fold.evaluate().single.getSemanticsData().label, 'Thought for 4 s');
    semantics.dispose();
  });
}
