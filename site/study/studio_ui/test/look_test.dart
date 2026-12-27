import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_studio/design/theme.dart';
import 'package:stint_studio/stint_studio.dart';
import 'package:studio_ui/studio_ui.dart' show StudioMeter, studioLoadFonts;

import '../../stint_core/test/support/screen.dart';

// What is Studio's own on the pages: the running task on the transport, the
// day's tasks as tracks on one scale, a level for everybody at work, and the
// styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintStudio(launch: launch, repository: repository),
    loadFonts: studioLoadFonts,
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

  testWidgets('the transport stands over every page of a desktop', (
    tester,
  ) async {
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

  testWidgets('stopped, the transport says so and offers a task to start', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    await press(tester, w.stopTimer);
    expect(find.text('01:42:00'), findsNothing);
    await press(tester, w.startTimer);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('everybody at work has a level that moves, or lies still', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1600);
    final section = tester.getRect(find.text(w.atWorkNow.toUpperCase()));
    final levels = [
      for (final meter in find.byType(StudioMeter).evaluate())
        if (tester.getRect(find.byWidget(meter.widget)).top > section.bottom)
          meter,
    ];
    // Maya, four teammates, and the agents that are at something.
    expect(levels.length, greaterThanOrEqualTo(6));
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
