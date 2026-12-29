// The words of a toast stay as clear of its edge with an action as without.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

void main() {
  const long = 'The new names stay in the plan of the guide and in its notes';

  /// The room over and under the words of a toast.
  Future<(double, double)> room(
    WidgetTester tester,
    String message, {
    required bool action,
  }) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page');
    await tester.pumpWidget(const OneApp(home: SizedBox.expand(key: page)));
    await tester.pump();
    showOneToast(
      tester.element(find.byKey(page)),
      Text(message),
      actionLabel: action ? const Text('Undo') : null,
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final words = find.text(message);
    final note = tester.getRect(
      find
          .ancestor(
            of: words,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ConstrainedBox &&
                  widget.constraints == const BoxConstraints(minHeight: 36.7),
            ),
          )
          .first,
    );
    final text = tester.getRect(words);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    return (text.top - note.top, note.bottom - text.bottom);
  }

  for (final message in ['Kept', long]) {
    testWidgets('"$message" has as much room with an action', (tester) async {
      final (top, bottom) = await room(tester, message, action: false);
      final (topBeside, bottomBeside) = await room(
        tester,
        message,
        action: true,
      );
      expect(topBeside, greaterThan(top - .1));
      expect(bottomBeside, greaterThan(bottom - .1));
    });
  }
}
