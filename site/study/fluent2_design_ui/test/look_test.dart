import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Fluent's own on the pages: one bar over all of them, what belongs to a
// page in a pane at the window's end, and forms in a panel there.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
    loadFonts: loadStintFluent2Fonts,
  );
  checkEnds(studio);
  checkFacesAtEnds(studio);

  testWidgets('one bar over every page begins the same things, what the page '
      'begins first', (tester) async {
    double startOf(String label) =>
        tester.getRect(find.bySemanticsLabel(label).last).left;
    for (final (page, first) in [
      ('today', w.newTask),
      ('tasks', w.newTask),
      ('projects', w.newProject),
      ('project&id=guide', w.newProject),
      ('chat&id=quill', w.newChat),
      ('time', w.addEntry),
      ('settings', w.newTask),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      final all = [w.newTask, w.newProject, w.newChat, w.addEntry];
      for (final name in all) {
        expect(control(name), findsOne, reason: '$name on $page');
        expect(
          startOf(first),
          lessThanOrEqualTo(startOf(name)),
          reason: '$first before $name on $page',
        );
      }
    }
  });

  testWidgets('the timer that runs is stopped from any page, and leads to '
      'Today', (tester) async {
    await studio.open(tester, 'page=time', width: 1440);
    await press(tester, starting(w.runningTimer));
    expect(words(tester), contains(w.todaysPlan));
    await studio.open(tester, 'page=settings', width: 1440);
    await press(tester, w.stopTimer);
    expect(control(w.stopTimer), findsNothing);
    expect(control(starting(w.runningTimer)), findsNothing);
  });

  testWidgets('what belongs to a page stands in a pane at its end', (
    tester,
  ) async {
    for (final (page, inside) in [
      ('detail', w.assignee),
      ('project&id=guide', w.editProject),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      final box = tester.getRect(find.bySemanticsLabel(starting(inside)).last);
      expect(box.left, greaterThan(1440 - 340), reason: page);
    }
  });

  // The talk stood off the middle, where the project's other views begin.
  testWidgets("a project's three views stand in the middle of their page", (
    tester,
  ) async {
    for (final lang in ['en', 'ar']) {
      for (final width in [1920.0, 2560.0]) {
        await studio.open(
          tester,
          'page=project&id=guide&lang=$lang',
          width: width,
          height: 1100,
        );
        final w = StintWords(StintLanguage.forCode(lang));
        for (final view in [w.talk, w.tasks, w.files]) {
          await press(tester, starting(view));
          final page = find.byWidgetPredicate(
            (it) => '${it.runtimeType}' == '_Page',
          );
          final all = tester.getRect(page.last);
          final head = tester.getRect(
            find.descendant(
              of: page.last,
              matching: find.byWidgetPredicate(
                (it) => '${it.runtimeType}' == '_Head',
              ),
            ),
          );
          final edges = tester
              .widget<Padding>(
                find
                    .descendant(
                      of: page.last,
                      matching: find.byWidgetPredicate(
                        (it) => it is Padding && it.padding.horizontal > 40,
                      ),
                    )
                    .first,
              )
              .padding
              .resolve(TextDirection.ltr);
          final where = '$lang, $width, $view: $all $head';
          expect(
            edges.left,
            moreOrLessEquals(edges.right, epsilon: 2),
            reason: where,
          );
        }
      }
    }
  });

  testWidgets('a form comes in as a panel at the end, on a phone from below', (
    tester,
  ) async {
    await studio.open(tester, 'page=time', width: 1440);
    await press(tester, w.addEntry);
    expect(tester.getRect(find.byType(Fluent2Sheet)).right, 1440);
    await studio.open(tester, 'page=time');
    await press(tester, w.addEntry);
    expect(find.byType(Fluent2BottomSheet), findsOne);
  });

  testWidgets('the places give their names up and take them back', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    double page() => tester.getRect(find.text(w.greeting)).left;
    final before = page();
    await press(tester, 'Collapse navigation');
    expect(find.text(w.projects).hitTestable(), findsNothing);
    expect(control(w.projects), findsOne);
    expect(page(), lessThan(before));
    await press(tester, 'Expand navigation');
    expect(page(), before);
  });
}
