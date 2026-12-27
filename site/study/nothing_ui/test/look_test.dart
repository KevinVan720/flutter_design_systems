import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_nothing/design/theme.dart';
import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/screen.dart';

// What is Nothing's own on the pages: a home screen whose squares lie on one
// grid, and agents as glyphs of dots that play while they work.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintNothing(launch: launch, repository: repository),
    loadFonts: nothingLoadFonts,
  );

  // The glyphs in sight, by whether they play.
  Iterable<bool> glyphs(WidgetTester tester) => [
    for (final paint in tester.widgetList<CustomPaint>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            '${widget.painter.runtimeType}' == '_GlyphPainter',
      ),
    ))
      (paint.painter! as dynamic).beat != null,
  ];

  testWidgets('the first squares of Today are as wide as each other, and as '
      'high as they are wide', (tester) async {
    for (final (width, across) in [(402.0, 2), (834.0, 4), (1440.0, 4)]) {
      await studio.open(tester, 'page=today', width: width, height: 3000);
      final dial = tester.getRect(find.byType(NothingGauge).first);
      final task = tester.getRect(
        find
            .ancestor(
              of: find.text(w.runningTimer.toUpperCase()),
              matching: find.byType(NothingCard),
            )
            .first,
      );
      expect(dial.width, dial.height, reason: 'at $width');
      expect(task.height, greaterThanOrEqualTo(task.width), reason: '$width');
      expect(task.left, greaterThan(dial.right), reason: 'at $width');
      final day = tester.getRect(
        find
            .ancestor(
              of: find.text(w.today.toUpperCase()),
              matching: find.byType(NothingCard),
            )
            .first,
      );
      expect(day.width, task.width, reason: 'at $width');
      expect(day.top == task.top, across == 4, reason: 'at $width');
    }
  });

  testWidgets('a glyph plays while its agent works, and rests with it', (
    tester,
  ) async {
    // Pin waits for an answer; the others are at work.
    await studio.open(tester, 'page=chat&id=pin', width: 402);
    expect(glyphs(tester), isNot(contains(true)));
    await studio.open(tester, 'page=chats', width: 402);
    expect(glyphs(tester).where((plays) => plays), hasLength(2));

    // In a talk only the answer that is on its way.
    await studio.open(tester, 'page=chat&id=pin', width: 402);
    await write(tester, w.messageTo('Pin'), 'Remind Leo of the captions');
    await press(tester, w.send);
    expect(glyphs(tester), contains(true));
    await letWork(tester);
    expect(glyphs(tester), isNot(contains(true)));
  });

  testWidgets('under Reduce Motion no glyph plays', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await studio.open(tester, 'page=chats', width: 402);
    expect(glyphs(tester), isNotEmpty);
    expect(glyphs(tester), isNot(contains(true)));
  });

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
}
