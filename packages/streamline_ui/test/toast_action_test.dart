// The action of a toast stands on the line of its message, and in the middle of
// several.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  RenderParagraph wordsOf(WidgetTester tester, String words) =>
      tester.renderObject(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is RichText &&
                  widget.text.toPlainText().toLowerCase() ==
                      words.toLowerCase(),
            )
            .last,
      );

  Rect rectOf(WidgetTester tester, String words) {
    final text = wordsOf(tester, words);
    return MatrixUtils.transformRect(
      text.getTransformTo(null),
      Offset.zero & text.size,
    );
  }

  double lineOf(WidgetTester tester, String words) {
    final text = wordsOf(tester, words);
    return MatrixUtils.transformPoint(
      text.getTransformTo(null),
      Offset(
        0,
        text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!,
      ),
    ).dy;
  }

  Future<void> show(
    WidgetTester tester,
    double width,
    String message, [
    String? title,
  ]) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page');
    await tester.pumpWidget(
      const StreamlineApp(home: SizedBox.expand(key: page)),
    );
    await tester.pump();
    showStreamlineToast(
      tester.element(find.byKey(page)),
      Text(message),
      title: title == null ? null : Text(title),
      actionLabel: const Text('Undo'),
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  const long = 'The new names stay in the plan of the guide and in its notes';
  for (final width in [402.0, 1200.0]) {
    testWidgets('the action stands on the line of the message, in a window '
        '${width.round()} wide', (tester) async {
      await show(tester, width, 'Kept');
      expect(lineOf(tester, 'Undo'), closeTo(lineOf(tester, 'Kept'), .5));
      await close(tester);
    });

    testWidgets('the action stands in the middle of several lines, in a window '
        '${width.round()} wide', (tester) async {
      await show(tester, width, long);
      final words = rectOf(tester, long);
      expect(words.height, greaterThan(30), reason: 'several lines');
      expect(rectOf(tester, 'Undo').center.dy, closeTo(words.center.dy, 2));
      await close(tester);

      await show(tester, width, long, 'Kept');
      final both = rectOf(tester, 'Kept').expandToInclude(rectOf(tester, long));
      expect(rectOf(tester, 'Undo').center.dy, closeTo(both.center.dy, 2));
      await close(tester);
    });
  }
}
