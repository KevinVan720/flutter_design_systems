import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_keycap/design/theme.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Keycap's own on the pages: the answers one reaches from the keyboard,
// what runs is held down, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintKeycap(launch: launch, repository: repository),
    loadFonts: keycapLoadFonts,
  );

  /// How far the key [of] is down on its switch.
  double travel(WidgetTester tester, Finder of) => tester
      .widget<AnimatedKeycapCap>(
        find.ancestor(of: of, matching: find.byType(AnimatedKeycapCap)).first,
      )
      .decoration
      .travel;

  checkEnds(studio);
  checkFacesAtEnds(studio);
  checkOneSize(studio);
  checkPicks(studio);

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

  testWidgets('the number keys press the answers of the first question', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    final first = drawn(w.sendNow);
    expect(first, findsOne);
    expect(
      find.descendant(
        of: find.ancestor(of: first, matching: find.byType(AnimatedKeycapCap)),
        matching: find.text('1'),
      ),
      findsOne,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
    await settle(tester);
    expect(travel(tester, first), 1, reason: 'held down with the key');
    expect(drawn(w.slideToSend), findsNothing, reason: 'it answers coming up');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
    await settle(tester);
    expect(drawn(w.slideToSend), findsOne);
  });

  testWidgets('a number answers nothing while something else has the keyboard, '
      'with a shortcut, on a phone, or once it is turned off', (tester) async {
    Future<void> one() async {
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await settle(tester);
      expect(drawn(w.slideToSend), findsNothing);
    }

    await studio.open(tester, 'page=today', width: 402);
    await one();
    await studio.open(tester, 'page=today', width: 1440);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await one();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, w.searchOrAsk);
    await one();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    await press(tester, '${w.settings}, Maya Reed');
    await press(tester, 'Answer on Today with the number keys');
    await press(tester, starting(w.nameOf(Place.today)));
    await one();
  });

  testWidgets('the space bar is held down while the time runs', (tester) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      expect(travel(tester, drawn(w.stopTimer)), keycapLatchTravel);
      await press(tester, w.stopTimer);
      expect(travel(tester, drawn(w.startTimer)), 0);
      await press(tester, w.startTimer);
      expect(travel(tester, drawn(w.stopTimer)), keycapLatchTravel);
    }
  });

  testWidgets("a task of the plan holds its key down when it is done", (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 3000,
      );
      final task = kept.snapshot.tasks.firstWhere(
        (task) => task.due == studyToday && !task.done,
      );
      final row = find.byKey(ValueKey('plan-${task.id}'));
      bool down() => tester
          .widget<KeycapToggleKey>(
            find.descendant(of: row, matching: find.byType(KeycapToggleKey)),
          )
          .latched;
      expect(down(), isFalse);
      await tester.tap(row);
      await settle(tester);
      expect(down(), isTrue);
      await tester.tap(row);
      await settle(tester);
      expect(down(), isFalse);
    }
  });
}
