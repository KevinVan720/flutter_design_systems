// Names in Chinese signs: a calendar's weekdays stand apart, and a segmented
// control in a narrow place stacks its choices rather than break a name.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Future<void> _show(WidgetTester tester, Widget child, double width) async {
  await tester.pumpWidget(
    PixelApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh')],
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the weekdays over a month show their own sign', (tester) async {
    await _show(
      tester,
      PixelCalendar(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 11, 30),
        onDateChanged: (_) {},
      ),
      260,
    );
    for (final day in '一二三四五六日'.split('')) {
      expect(find.text(day), findsOne, reason: day);
    }
  });

  testWidgets('a choice\'s name stays on one line at every width', (
    tester,
  ) async {
    // A test's text breaks at a space alone; a browser's, between any two signs.
    const names = ['截止 日期', '优先 级别', '标题 名称'];
    for (var width = 160.0; width <= 320; width += 8) {
      await _show(
        tester,
        PixelSegmentedButton<int>(
          value: 0,
          onChanged: (_) {},
          expanded: true,
          options: [
            for (final (i, name) in names.indexed)
              PixelToggleOption(value: i, label: name),
          ],
        ),
        width,
      );
      for (final name in names) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        final lines = words
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: name.length),
            )
            .map((box) => box.top)
            .toSet();
        expect(lines, hasLength(1), reason: '$name at $width');
      }
    }
  });
}
