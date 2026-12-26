// A timeline's line runs under the middle of its marks: the tone's own glyph,
// and a mark for work in its place.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  setUpAll(termLoadFonts);

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('mark and line share a middle, ${locale.languageCode}, '
          'text at $scale', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          TermApp(
            locale: locale,
            supportedLocales: const [Locale('en'), Locale('ar')],
            home: const Align(
              alignment: AlignmentDirectional.topStart,
              child: TermTimeline(
                entries: [
                  TermTimelineEntry(
                    time: '14:02',
                    title: Text('build passed'),
                    tone: TermTone.success,
                  ),
                  TermTimelineEntry(
                    time: '14:04',
                    title: Text('tests'),
                    mark: TermWorkMark(state: RawWorkState.done),
                  ),
                  TermTimelineEntry(time: '14:09', title: Text('release')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Finder within(Finder matching) =>
            find.descendant(of: find.byType(TermTimeline), matching: matching);
        final lines = within(find.byType(ColoredBox));
        expect(lines, findsNWidgets(2));
        final glyphs = within(
          find.byWidgetPredicate((w) => w is Text && w.data?.length == 1),
        );
        final middles = [
          tester.getCenter(glyphs.first).dx,
          tester.getCenter(find.byType(TermWorkMark)).dx,
        ];
        for (final (i, middle) in middles.indexed) {
          expect(
            tester.getCenter(lines.at(i)).dx,
            moreOrLessEquals(middle, epsilon: .5),
            reason: 'entry $i',
          );
        }
      });
    }
  }
}
