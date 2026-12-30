import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_comic/design/theme.dart';
import 'package:stint_comic/stint_comic.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Comic's own on the pages: who speaks has a balloon, an agent at work a
// cloud, and the styles the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintComic(launch: launch, repository: repository),
    loadFonts: comicLoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  for (final style in siteStyles.keys) {
    testWidgets('every page fits in $style', (tester) async {
      for (final width in [402.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks',
          'tasks&layout=list',
          'detail',
          'time',
          'report',
          'projects',
          'team',
          'project&id=guide',
          'chats',
          'chat&id=tally',
          'chat&id=new',
          'settings',
        ]) {
          await studio.open(tester, 'page=$page&preset=$style', width: width);
          fits(tester, '$page in $style at ${width.round()}');
        }
      }
    });
  }

  ComicBalloon balloonOf(WidgetTester tester, String words) => tester.widget(
    find.ancestor(of: find.text(words), matching: find.byType(ComicBalloon)),
  );

  testWidgets('the words in a cloud have the ink of its paper', (tester) async {
    for (final theme in ['light', 'dark']) {
      await studio.open(tester, 'page=chat&theme=$theme');
      await tester.enterText(find.byType(EditableText).last, 'One line?');
      await settle(tester);
      tester.semantics.tap(control(starting(w.send)).last);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      final cloud = find.byWidgetPredicate(
        (it) => it is ComicBalloon && it.form == ComicBalloonForm.cloud,
      );
      final colors = ComicTheme.of(tester.element(cloud)).colors;
      final words = tester.widgetList<RichText>(
        find.descendant(of: cloud, matching: find.byType(RichText)),
      );
      final quiet = {
        for (final it in words)
          if (it.text.toPlainText() == w.atWork) it.text.style!.color,
      };
      expect(quiet, {colors.onPaperSecondary}, reason: theme);
      await letWork(tester);
    }
  });

  testWidgets('a person says what they are at, an agent thinks of it', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1600);
    expect(
      balloonOf(tester, 'Describe the pictures').form,
      ComicBalloonForm.cloud,
    );
    expect(balloonOf(tester, 'Check the specimen captions').form, isNull);
    // A question is said to Maya, by whoever asks it.
    expect(
      balloonOf(tester, w.questionOn(CardKind.names)).tail,
      ComicTail.side,
    );
  });
}
