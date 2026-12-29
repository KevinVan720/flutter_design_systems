// The action of a toast stands on the line of its message.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      await tester.pumpWidget(const GlassApp(home: SizedBox.expand(key: page)));
      await tester.pump();
      // A larger word stands on the same line, not in the middle of it.
      GlassToaster.show(
        tester.element(find.byKey(page)),
        RawToast(
          message: 'Kept',
          actionLabel: 'Undo',
          actionWidget: const Text('Undo', style: TextStyle(fontSize: 21)),
          onAction: () {},
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(lineOf(tester, 'Undo'), closeTo(lineOf(tester, 'Kept'), .5));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
