import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart' show GlossGroundScope;
import 'package:stint_core/stint_core.dart';
import 'package:stint_gloss/design/theme.dart';
import 'package:stint_gloss/fonts.dart';
import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/screen.dart';

// What is Gloss's own on the pages: the toolbar over the window, the source list,
// the drawer a task slides out in, wells that add up, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintGloss(launch: launch, repository: repository),
    loadFonts: loadGlossSiteFonts,
  );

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

  testWidgets('the time of the running task stands once on every page of a '
      'desktop', (tester) async {
    for (final page in ['today', 'tasks', 'time', 'projects', 'settings']) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(find.text('01:42:00'), findsOne, reason: page);
    }
    // A phone has it on Today alone.
    await studio.open(tester, 'page=today', width: 402);
    expect(find.text('01:42:00'), findsOne);
    await studio.open(tester, 'page=tasks', width: 402);
    expect(find.text('01:42:00'), findsNothing);
  });

  testWidgets('a well adds up what lies in it', (tester) async {
    int minutes(String text) {
      final parts = RegExp(r'^(?:(\d+)h)?\s?(?:(\d+)m)?$').firstMatch(text)!;
      return int.parse(parts[1] ?? '0') * 60 + int.parse(parts[2] ?? '0');
    }

    final figure = RegExp(r'^(\d+h( \d+m)?|\d+m)$');
    List<int> beside(Finder total) {
      final well = tester.getRect(
        find.ancestor(of: total, matching: find.byType(GlossGroundScope)).first,
      );
      return [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final said?
              when figure.hasMatch(said) &&
                  well.contains(tester.getCenter(find.byWidget(e.widget))))
            minutes(said),
      ];
    }

    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 2400);
      final plan = beside(find.text(w.total));
      expect(plan, hasLength(5), reason: 'at $width');
      expect(plan.take(4).reduce((a, b) => a + b), plan.last);
    }
    // Every day before its entries, and the week at the foot.
    await studio.open(tester, 'page=time', width: 1440, height: 2400);
    final week = beside(find.text(w.weekTotal).last);
    final total = week.last, lines = week.sublist(0, week.length - 1);
    expect(lines.reduce((a, b) => a + b), 2 * total);
  });

  testWidgets('the toolbar has the places, the source list the projects and '
      'the chats, none cut', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    List<Rect> named(String name) => [
      for (final e in find.text(name).evaluate())
        tester.getRect(find.byWidget(e.widget)),
    ];
    for (final place in [Place.today, Place.tasks, Place.time]) {
      expect(
        named(w.nameOf(place)).where((r) => r.bottom < 70),
        hasLength(1),
        reason: place.name,
      );
    }
    for (final name in [
      'Open studio',
      'Field guide',
      'Workshop series',
      w.allProjects,
      'Tally',
      'Noor Haddad',
      'Pin',
      'Sam, Inez',
      'Quill',
    ]) {
      final listed = named(name).where((r) => r.left < 244 && r.top > 70);
      expect(listed, isNotEmpty, reason: name);
      expect(listed.first.right, lessThan(244), reason: name);
    }
  });

  testWidgets('a task of the list slides out beside it', (tester) async {
    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    await tester.tap(find.text('Edit the walking route'));
    await settle(tester);
    final list = tester.getRect(find.text(w.tasks).last);
    final drawer = tester.getRect(find.text(w.taskDetail));
    expect(drawer.left, greaterThan(list.right));
    expect(find.text('Confirm the print workshop'), findsOne);
    fits(tester, 'the drawer');
  });

  testWidgets('Enter sends what is written to an agent', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    final field = find.byType(EditableText).last;
    await tester.enterText(field, 'Is the brief ready?');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    expect(words(tester), contains('Is the brief ready?'));
    await letWork(tester);
  });
}
