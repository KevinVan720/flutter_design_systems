// The action of a toast stands beside the middle of its words, and under a sign
// it goes under them.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  const long = 'The new names stay in the plan of the guide and in its notes';

  Future<(Rect words, Rect action, Rect? sign)> show(
    WidgetTester tester,
    double width,
    String message, {
    bool sign = false,
  }) async {
    tester.view
      ..physicalSize = Size(width, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page'), mark = ValueKey('mark');
    await tester.pumpWidget(const WeApp(home: SizedBox.expand(key: page)));
    await tester.pump();
    showWeToast(
      tester.element(find.byKey(page)),
      Text(message),
      icon: sign ? const SizedBox.square(key: mark, dimension: 40) : null,
      actionLabel: const Text('Undo'),
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final rects = (
      tester.getRect(find.text(message)),
      tester.getRect(find.text('Undo')),
      sign ? tester.getRect(find.byKey(mark)) : null,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    return rects;
  }

  for (final width in [402.0, 1200.0]) {
    for (final message in ['Kept', long]) {
      testWidgets('"$message" has its action beside its middle, in a window '
          '${width.round()} wide', (tester) async {
        final (words, action, _) = await show(tester, width, message);
        expect(action.left, greaterThan(words.right));
        expect(action.center.dy, closeTo(words.center.dy, .5));
      });

      testWidgets('"$message" under a sign has its action under it, all in the '
          'middle, in a window ${width.round()} wide', (tester) async {
        final (words, action, sign) = await show(
          tester,
          width,
          message,
          sign: true,
        );
        expect(action.top, greaterThan(words.bottom));
        for (final part in [words, action, sign!]) {
          expect(part.center.dx, closeTo(width / 2, .5));
        }
      });
    }
  }
}
