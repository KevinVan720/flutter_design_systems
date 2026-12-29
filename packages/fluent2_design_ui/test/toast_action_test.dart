// The action of a toast stands on the line of its message, and so does its glyph.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  double lineOf(WidgetTester tester, String words) {
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.textContaining(RegExp('^$words\$', caseSensitive: false)).last,
        matching: find.byType(RichText),
        matchRoot: true,
      ),
    );
    return MatrixUtils.transformPoint(
      text.getTransformTo(null),
      Offset(
        0,
        text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!,
      ),
    ).dy;
  }

  for (final width in [402.0, 1200.0]) {
    testWidgets('the action stands on the line of the message, in a window '
        '${width.round()} wide', (tester) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const page = ValueKey('page');
      await tester.pumpWidget(
        const Fluent2App(home: SizedBox.expand(key: page)),
      );
      await tester.pump();
      showFluent2Toast(
        tester.element(find.byKey(page)),
        'Kept',
        actionLabel: 'Undo',
        onAction: () {},
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(lineOf(tester, 'Undo'), closeTo(lineOf(tester, 'Kept'), .5));
      expect(
        tester.getCenter(find.byType(Icon).last).dy,
        closeTo(
          tester.getCenter(find.text('Kept', findRichText: true).last).dy,
          .5,
        ),
        reason: 'the glyph stands in the middle of the first line',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
