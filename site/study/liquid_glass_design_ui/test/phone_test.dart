import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// What a phone's pages do that a wider window's don't: what stands on one line, where words start, and that nothing moves or goes away for no
// reason.
void main() {
  setUpAll(() async {
    final loader = FontLoader('Roboto');
    for (final name in ['Roboto-Regular', 'Roboto-SemiBold', 'Roboto-Bold']) {
      loader.addFont(File('assets/fonts/$name.ttf').readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  });

  final w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester tester, String query, {Duration latency = Duration.zero}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning, latency: latency),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a list pulled down to refresh stays on the page until the new one has come', (tester) async {
    await open(tester, 'page=tasks', latency: const Duration(milliseconds: 300));
    final row = find.text('Edit the walking route');
    final at = tester.getTopLeft(row);
    for (var time = 0; time < 2; time++) {
      final finger = await tester.startGesture(const Offset(200, 300));
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(const Offset(0, 22));
        await tester.pump(const Duration(milliseconds: 16));
        expect(row, findsOneWidget);
      }
      await finger.up();
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(row, findsOneWidget, reason: 'picture $i');
      }
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(row), at);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the greeting and the date share a line where both fit', (tester) async {
    Finder date() => find.textContaining(w.weekday(studyToday)).first;
    await open(tester, 'page=today');
    final hello = tester.getRect(find.text(w.greeting)), day = tester.getRect(date());
    expect(day.right, closeTo(402 - 16, .5));
    expect(day.center.dy, closeTo(hello.center.dy, 4));
    await open(tester, 'page=today&scale=2');
    expect(tester.getRect(date()).top, greaterThanOrEqualTo(tester.getRect(find.text(w.greeting)).bottom));
  });

  testWidgets('the keys to the week before and after are 44 to press, with no glass under them', (tester) async {
    for (final page in ['time', 'report']) {
      await open(tester, 'page=$page');
      final before = find.bySemanticsLabel(w.previousWeek);
      expect(tester.getSize(before), const Size(44, 44));
      expect(find.ancestor(of: before, matching: find.byType(GlassButton)), findsNothing);
      final week = find.text(w.weekRange(mondayOf(studyToday)));
      expect(week, findsOneWidget);
      await tester.tap(before);
      await tester.pumpAndSettle();
      expect(week, findsNothing);
    }
  });

  testWidgets("a day's hours stand at the end of its row, over those of its entries", (tester) async {
    await open(tester, 'page=time');
    final day = tester.getRect(find.text(w.dayHeading(studyToday)));
    final hours = find.descendant(of: find.byType(GlassDisclosure).first, matching: find.text(w.duration(165)));
    expect(tester.getRect(hours).center.dy, closeTo(day.center.dy, 1));
    expect(tester.getRect(hours).left, greaterThan(280));
  });

  testWidgets('headings, rows and the words in a card start on one line', (tester) async {
    await open(tester, 'page=time');
    final at = tester.getTopLeft(find.text(w.entries)).dx;
    expect(at, closeTo(36, .5));
    for (final words in [w.weekTarget, w.dayHeading(studyToday)]) {
      expect(tester.getTopLeft(find.text(words)).dx, closeTo(at, .5), reason: words);
    }
    await open(tester, 'page=today');
    for (final words in [w.openTasks, 'Proof the studio map']) {
      expect(tester.getTopLeft(find.text(words).first).dx, closeTo(at, .5), reason: words);
    }
  });

  testWidgets("the Comments segment keeps its name where it is as it is opened, and only loses its count", (tester) async {
    await open(tester, 'page=detail');
    final name = find.descendant(of: find.byType(GlassSegmentedControl<TaskView>), matching: find.text(w.comments));
    final at = tester.getTopLeft(name.first);
    await tester.tap(name.first);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(name.first), at);
    expect(find.text(w.commentsTab(5)), findsNothing);
  });

  testWidgets("a project's steps alone say its stage, and are heard as it", (tester) async {
    await open(tester, 'page=project');
    expect(find.text(w.stage), findsNothing);
    expect(find.bySemanticsLabel(w.stageOf(ProjectStage.fieldwork)), findsOneWidget);
  });
}
