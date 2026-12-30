// A date's window on a phone at larger pixels: a month whole, each day in a
// tile that holds its figures.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  for (final pixel in [2.0, 3.0]) {
    testWidgets('pixels of $pixel', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PixelApp(
          theme: PixelThemeData.light().copyWith(pixelSize: pixel),
          home: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 300),
            child: Align(
              alignment: Alignment.topCenter,
              child: PixelDatePicker(
                labelText: 'Due date',
                value: DateTime(2026, 11, 20),
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                currentDate: DateTime(2026, 11, 20),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Due date').last);
      await tester.pump();
      if (find.text('19').evaluate().isEmpty) {
        await tester.tap(find.textContaining('2026').first);
      }
      await tester.pumpAndSettle();
      RenderParagraph words(String text) =>
          tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(text).last,
              matching: find.byType(RichText),
            ),
          );
      expect(words('November 2026').didExceedMaxLines, isFalse);
      // Two figures are 11 pixels wide; a pixel's room and the tile's edge
      // stand at either side of them.
      final column =
          (tester.getCenter(find.text('20').last).dx -
                  tester.getCenter(find.text('19').last).dx)
              .abs();
      expect(column, greaterThanOrEqualTo(15 * pixel));
    });
  }
}
