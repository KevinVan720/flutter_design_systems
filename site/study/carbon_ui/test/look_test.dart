import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_carbon/design/theme.dart';
import 'package:stint_carbon/stint_carbon.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Carbon's own on the pages: one console, whose header says what runs, and
// tables whose rows stand under the names of their columns and go by the one that
// is pressed.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintCarbon(launch: launch, repository: repository),
    loadFonts: carbonLoadFonts,
  );

  checkEnds(studio);

  double start(WidgetTester tester, String words) =>
      tester.getTopLeft(find.text(words).first).dx;

  testWidgets('a cell begins where the name of its column does', (
    tester,
  ) async {
    for (final (page, pairs) in [
      (
        'tasks&layout=list',
        [
          (w.project, 'Workshop series'),
          (w.status, 'In work'),
          (w.due, r'^Nov\s21'),
        ],
      ),
      ('projects', [(w.due, r'^Nov\s28')]),
      ('time', [(w.timeOfDay, '09:00.11:15')]),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440, height: 1400);
      for (final (head, cell) in pairs) {
        final table = find.textContaining(RegExp(cell)).evaluate().map((e) {
          return tester.getTopLeft(find.byElementPredicate((o) => o == e)).dx;
        });
        final heads = find.text(head).evaluate().map((e) {
          return tester.getTopLeft(find.byElementPredicate((o) => o == e)).dx;
        });
        // A status has its sign before the word.
        final before = head == w.status ? 24 : 0;
        expect(
          table.any(
            (at) => heads.any((from) => (at - before - from).abs() < 1),
          ),
          isTrue,
          reason: '$cell under $head on $page',
        );
      }
    }
  });

  testWidgets('a press on the name of a column puts the rows in its order', (
    tester,
  ) async {
    Future<void> by(String column) async {
      await tester.tap(
        find.bySemanticsLabel([w.sort, column].join(w.listSeparator)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    double top(String words) => tester.getTopLeft(find.text(words).last).dy;

    await studio.open(tester, 'page=projects', width: 1440);
    expect(top('Workshop series'), greaterThan(top('Field guide')));
    await by(w.name);
    expect(top('Open studio'), greaterThan(top('Field guide')));
    await by(w.name);
    expect(top('Workshop series'), lessThan(top('Field guide')));

    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    expect(find.text(w.today), findsWidgets);
    await by(w.title);
    expect(top('Add up November'), lessThan(top('Check the plant names')));

    await studio.open(tester, 'page=time', width: 1440, height: 1400);
    final days = [
      for (final day in [16, 20]) 'Nov\\s$day',
    ];
    double day(String day) =>
        tester.getTopLeft(find.textContaining(RegExp('$day\$'))).dy;
    expect(day(days[1]), lessThan(day(days[0])));
    await by(w.date);
    expect(day(days[1]), greaterThan(day(days[0])));
  });

  testWidgets('what runs is in the header, once, and leads to the timer', (
    tester,
  ) async {
    final said = [w.runningTimer, 'Proof the studio map'].join(w.listSeparator);
    for (final page in ['tasks', 'projects', 'time', 'chats']) {
      for (final width in [402.0, 834.0, 1440.0]) {
        await studio.open(tester, 'page=$page', width: width);
        expect(
          find.bySemanticsLabel(said),
          findsOneWidget,
          reason: '$page at $width',
        );
      }
    }
    await tester.tap(find.bySemanticsLabel(said));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(w.greeting), findsOneWidget);
    // Large on Today, it is not said twice there.
    expect(find.bySemanticsLabel(said), findsNothing);
  });

  testWidgets('a phone shows on its first screen that the timer runs', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 402);
    final said = [w.runningTimer, 'Proof the studio map'].join(w.listSeparator);
    expect(tester.getRect(find.bySemanticsLabel(said)).bottom, lessThan(160));
    await tester.tap(find.bySemanticsLabel(said));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(start(tester, w.stopTimer), greaterThan(0));
    expect(tester.getRect(find.text(w.stopTimer)).bottom, lessThan(874));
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
