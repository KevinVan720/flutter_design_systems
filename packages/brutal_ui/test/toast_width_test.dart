import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The toast that says [message], in a window [width] wide.
Future<Rect> _toast(WidgetTester tester, String message, double width) async {
  tester.view
    ..physicalSize = Size(width, 800)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    BrutalApp(
      theme: BrutalThemeData.light(),
      home: Builder(
        builder: (context) => BrutalButton(
          onPressed: () => showBrutalToast(
            context,
            message,
            actionLabel: 'Undo',
            onAction: () {},
          ),
          child: const Text('Keep'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Keep'));
  await tester.pumpAndSettle();
  return tester.getRect(
    find
        .ancestor(of: find.text(message), matching: find.byType(BrutalSurface))
        .first,
  );
}

void main() {
  for (final width in [402.0, 1440.0]) {
    testWidgets('a toast is as wide as its words, $width wide', (tester) async {
      final short = await _toast(tester, 'Kept', width);
      await tester.pumpWidget(const SizedBox.shrink());
      final long = await _toast(
        tester,
        'The three new plant names stay in the field guide, and Quill sets '
        'the captions anew this afternoon',
        width,
      );
      expect(short.width, lessThan(long.width));
      expect(short.center.dx, moreOrLessEquals(width / 2, epsilon: 1));
      // Between the words and the rule before Undo no more than their inset.
      final words = tester.getRect(find.textContaining('The three new'));
      expect(
        tester.getRect(find.text('Undo')).left - words.right,
        lessThan(40),
      );
      expect(long.width, lessThanOrEqualTo(480));
      expect(tester.takeException(), isNull);
    });
  }
}
