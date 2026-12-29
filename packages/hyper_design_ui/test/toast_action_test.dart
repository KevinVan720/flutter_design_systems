// The action of a toast ends as far from its edge as the toast begins.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  testWidgets('as much room after the action as before its words', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page');
    await tester.pumpWidget(const HyperApp(home: SizedBox.expand(key: page)));
    await tester.pump();
    showHyperToast(
      tester.element(find.byKey(page)),
      const Text('Kept'),
      actionLabel: const Text('Undo'),
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    // The toast stands in the middle of the window.
    final start = tester.getRect(find.text('Kept')).left;
    final end = tester.getRect(find.text('Undo')).right;
    expect(start, closeTo(1200 - end, .5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
