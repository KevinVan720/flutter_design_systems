import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// A round body holds its words at their corners, on one line and on many.
void main() {
  setUpAll(comicLoadFonts);

  for (final form in ComicBalloonForm.values) {
    testWidgets('words stay inside, ${form.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (width, words) in const [
        (700.0, 'It fits on one line.'),
        (420.0, 'The printer needs the files for the proof by 4 today.'),
        (
          402.0,
          'The 24 pages and the map are ready for Millrace Press. The Trust '
              'hasn’t approved plate 9 yet. Shall I send them now, or ask the '
              'Trust first?',
        ),
      ]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpWidget(
          ComicApp(
            key: UniqueKey(),
            home: ComicScaffold(
              body: ComicBalloon(Text(words), form: form, tail: ComicTail.none),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final drawn = find.descendant(
          of: find.byType(ComicBalloon),
          matching: find.byType(CustomPaint),
        );
        final origin = tester.getTopLeft(drawn.first);
        // Clear of the air a line has over and under its letters.
        final room = tester
            .getRect(
              find.descendant(
                of: find.byType(ComicBalloon),
                matching: find.byType(RichText),
              ),
            )
            .shift(-origin)
            .deflate(4);
        expect(
          tester.renderObject(drawn.first),
          paints..path(
            includes: [
              room.topLeft,
              room.topRight,
              room.bottomLeft,
              room.bottomRight,
            ],
          ),
          reason: words,
        );
      }
    });
  }
}
