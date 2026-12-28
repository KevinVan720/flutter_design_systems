import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The words and the action of a toast that says [message].
Future<(Rect, Rect)> _toast(
  WidgetTester tester,
  String message,
  double width,
) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      home: Builder(
        builder: (context) => CivicButton(
          onPressed: () => CivicToast.show(
            context,
            message,
            actionLabel: 'Undo',
            onActionPressed: () {},
          ),
          child: const Text('Keep'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Keep'));
  await tester.pumpAndSettle();
  return (
    tester.getRect(find.text(message)),
    tester.getRect(find.text('Undo')),
  );
}

void main() {
  for (final width in [402.0, 1440.0]) {
    testWidgets('a toast is as wide as its words, $width wide', (tester) async {
      final (words, undo) = await _toast(tester, 'Kept', width);
      // The action follows the words, and both are near the middle: Close
      // stands after them.
      expect(undo.left - words.right, lessThan(20));
      expect(undo.center.dy, closeTo(words.center.dy, .5));
      expect((words.left + undo.right) / 2, closeTo(width / 2, 40));
      await tester.pumpWidget(const SizedBox.shrink());
      final (long, last) = await _toast(
        tester,
        'The three new plant names stay in the field guide, and Quill sets '
        'the captions anew this afternoon before the printer closes',
        width,
      );
      expect(last.right, lessThan(width));
      expect(long.left, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  }
}
