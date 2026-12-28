import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/design/theme.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is HyperOS's own on the pages: Today is a weather page, every other place
// white groups with what runs in an island over them.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintHyperDesign(launch: launch, repository: repository),
    loadFonts: hyperLoadFonts,
  );
  checkEnds(studio);
  checkFacesAtEnds(studio);

  Finder timer() => find.bySemanticsLabel(
    [w.runningTimer, 'Open studio'].join(w.listSeparator),
  );
  Finder agents() => find.bySemanticsLabel(RegExp('^${w.atWorkNow}, '));

  // Until all is still an agent would be through with its work.
  Future<void> moment(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
  }

  HyperBackdrop? sky(WidgetTester tester) =>
      tester.widget<HyperScaffold>(find.byType(HyperScaffold)).backdrop;

  testWidgets('Today stands in the sky and says itself what runs', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      final before = sky(tester);
      expect(before, isNotNull);
      expect(find.text('01:42:00'), findsOneWidget);
      expect(timer(), findsNothing);
      expect(agents(), findsNothing);
      // One sky all the time: another one would come in over it.
      await tester.tap(find.text(w.stopTimer));
      await moment(tester);
      expect(identical(sky(tester), before), isTrue);
      await studio.open(tester, 'page=tasks', width: width);
      expect(sky(tester), isNull);
      expect(timer(), findsOneWidget);
      expect(agents(), findsOneWidget);
    }
  });

  testWidgets('a palette is another light in the sky', (tester) async {
    final shades = <Color>{};
    for (final palette in ['blue', 'orange', 'violet', 'graphite']) {
      for (final theme in ['light', 'night']) {
        await studio.open(tester, 'page=today&palette=$palette&theme=$theme');
        shades.add(sky(tester)!.shade!);
      }
    }
    expect(shades, hasLength(8));
  });

  testWidgets('the timer stops in the island, from any page', (tester) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=projects', width: width);
      await tester.tap(timer());
      await moment(tester);
      expect(find.text('Proof the studio map'), findsOneWidget);
      await tester.tap(find.text(w.stopTimer));
      await moment(tester);
      expect(timer(), findsNothing);
      // The agents go on.
      expect(agents(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets("the island opens an agent's task", (tester) async {
    await studio.open(tester, 'page=time', width: 402);
    await tester.tap(agents());
    await moment(tester);
    await tester.tap(find.text('Add up November'));
    await moment(tester);
    expect(find.text(w.taskDetail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the island covers nothing', (tester) async {
    for (final lang in ['en', 'es', 'ar']) {
      for (final (width, height) in [
        (402.0, 874.0),
        (760.0, 1112.0),
        (834.0, 1112.0),
        (1112.0, 834.0),
        (1440.0, 900.0),
      ]) {
        for (final page in [
          'tasks',
          'tasks&layout=list',
          'detail',
          'projects',
          'project&id=guide',
          'chat&id=quill',
          'time',
          'settings',
        ]) {
          await studio.open(
            tester,
            'page=$page&lang=$lang',
            width: width,
            height: height,
          );
          if (page.endsWith('list') && width > 1000) {
            // The open task stands beside its list, with a name of its own.
            await tester.tap(find.byType(HyperListTile).first);
            await moment(tester);
          }
          final pieces = [
            for (final piece in tester.widgetList(find.byType(HyperPopover)))
              if ((piece as HyperPopover).width == 344)
                tester.getRect(find.byWidget(piece)),
          ];
          expect(pieces, hasLength(width > 600 && width < 900 ? 1 : 2));
          for (final words in tester.widgetList(find.byType(RichText))) {
            final finder = find.byWidget(words);
            if (find
                .ancestor(of: finder, matching: find.byType(HyperPopover))
                .evaluate()
                .isNotEmpty) {
              continue;
            }
            // What has scrolled away isn't there.
            var at = tester.getRect(finder);
            for (final view
                in find
                    .ancestor(of: finder, matching: find.byType(Scrollable))
                    .evaluate()) {
              final box = view.renderObject! as RenderBox;
              at = at.intersect(box.localToGlobal(Offset.zero) & box.size);
            }
            if (at.isEmpty || at.width < 0 || at.height < 0) continue;
            for (final piece in pieces) {
              expect(
                at.overlaps(piece.deflate(1)),
                isFalse,
                reason:
                    '$page in $lang at ${width.round()}: '
                    '"${(words as RichText).text.toPlainText()}" under it',
              );
            }
          }
        }
      }
    }
  });

  testWidgets(
    'the week has a line for each day until today, with when the work '
    'was done',
    (tester) async {
      await studio.open(tester, 'page=today', width: 402, height: 2400);
      Finder inWeek(String words) => find.descendant(
        of: find.widgetWithText(HyperCard, w.hoursThisWeek),
        matching: find.text(words),
      );
      for (final (day, from, to) in [
        ('Mon', '09:00', '14:30'),
        ('Thu', '09:00', '16:15'),
        (w.today, '07:00', '09:45'),
      ]) {
        final line = tester.getRect(inWeek(day));
        for (final hour in [from, to]) {
          expect(
            tester
                .widgetList(inWeek(hour))
                .map((text) => tester.getRect(find.byWidget(text)).center.dy),
            contains(moreOrLessEquals(line.center.dy, epsilon: 3)),
            reason: '$day $hour',
          );
        }
      }
      expect(find.text('Sat'), findsNothing);
    },
  );

  testWidgets('every day has its bar over the same hours', (tester) async {
    for (final page in ['today', 'time']) {
      for (final width in [402.0, 834.0, 1440.0]) {
        await studio.open(tester, 'page=$page', width: width, height: 2400);
        final bars = [
          for (final bar in tester.widgetList(
            find.byWidgetPredicate(
              (widget) => '${widget.runtimeType}' == '_DayBar',
            ),
          ))
            tester.getRect(find.byWidget(bar)).width,
        ]..sort();
        expect(bars, hasLength(5), reason: '$page at ${width.round()}');
        expect(
          bars.last,
          moreOrLessEquals(bars.first, epsilon: 1),
          reason: '$page at ${width.round()}',
        );
      }
    }
  });

  for (final style in siteStyles.keys) {
    testWidgets('every page fits in $style', (tester) async {
      for (final width in [402.0, 834.0, 1440.0]) {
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
