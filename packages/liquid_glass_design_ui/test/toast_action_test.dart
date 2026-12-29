// The action of a toast stands on the line of its message, and beside the middle of several lines.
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

    testWidgets('the action stands beside the middle of several lines, in a '
        'window ${width.round()} wide', (tester) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const page = ValueKey('page'), icon = ValueKey('icon');
      for (final (title, message) in [
        ('Sent', 'Mira gets it'),
        (null, 'The map of the ridge could not be saved, there is no room'),
      ]) {
        await tester.pumpWidget(
          const GlassApp(home: SizedBox.expand(key: page)),
        );
        await tester.pump();
        GlassToaster.show(
          tester.element(find.byKey(page)),
          RawToast(
            title: title,
            message: message,
            actionLabel: 'Undo',
            onAction: () {},
          ),
          icon: const SizedBox.square(key: icon, dimension: 20),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        final words = tester.getRect(find.text(message).last),
            top = title == null
                ? words.top
                : tester.getRect(find.text(title).last).top,
            middle = (top + words.bottom) / 2;
        expect(words.bottom - top, greaterThan(30));
        for (final beside in [find.text('Undo').last, find.byKey(icon).last]) {
          expect(tester.getCenter(beside).dy, closeTo(middle, .6));
        }
        // What asks how large it will be hears the same.
        final row = tester.renderObject<RenderFlex>(
          find
              .ancestor(of: find.text(message).last, matching: find.byType(Row))
              .first,
        );
        final RenderBox(:size, :constraints) = row;
        expect(row.getDryLayout(constraints), size);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    });
  }
}
