import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// A range of dates is shown whole, with large letters on more lines than one.
void main() {
  setUpAll(() => loadFontManifest(package: 'retro_desktop_ui'));

  for (final letters in [1.0, 1.5, 2.0, 3.0]) {
    testWidgets('a range is whole at ${(letters * 100).round()} %', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = letters;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final box = GlobalKey();
      await tester.pumpWidget(
        RetroDesktopApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              key: box,
              width: 340,
              child: RetroDesktopDateRangeField(
                value: RawDateRange(
                  DateTime(2026, 11, 23),
                  DateTime(2026, 12, 18),
                ),
                firstDate: DateTime(2026),
                lastDate: DateTime(2027, 12, 31),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final words = find.byWidgetPredicate(
        (part) => part is RichText && part.text.toPlainText().contains('–'),
      );
      final range = tester.renderObject<RenderParagraph>(words);
      expect(range.didExceedMaxLines, isFalse);
      // The box is as high as its lines, with room over and under them.
      final (field, lines) = (
        tester.getRect(find.byKey(box)),
        tester.getRect(words),
      );
      expect(lines.top - field.top, greaterThanOrEqualTo(4));
      expect(field.bottom - lines.bottom, greaterThanOrEqualTo(4));
    });
  }
}
