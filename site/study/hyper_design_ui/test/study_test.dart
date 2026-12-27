import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

void main() {
  const w = StintWords();

  void window(WidgetTester tester, double width) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
  }

  // The timer on Today never settles.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> launch(
    WidgetTester tester,
    StintLaunch options, {
    StintRepository? repo,
  }) async {
    await tester.pumpWidget(
      StintHyperDesign(
        key: UniqueKey(),
        launch: options,
        repository: repo ?? StintRepository(clock: () => studyMorning),
      ),
    );
    await rest(tester);
  }

  for (final width in [360.0, 800.0, 1440.0]) {
    for (final language in StintLanguage.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('the pages fit at $width, ${language.name}, ${scale}x', (
          tester,
        ) async {
          window(tester, width);
          for (final page in [
            'today',
            'tasks',
            'detail',
            'comments',
            'projects',
            'project',
            'team',
            'time',
            'report',
            'assistant',
            'settings',
          ]) {
            await launch(
              tester,
              StintLaunch.fromUri(
                Uri(
                  queryParameters: {
                    'page': page,
                    'lang': language.name,
                    'scale': '$scale',
                    'theme': scale == 1 ? 'light' : 'dark',
                  },
                ),
              ),
            );
            final wrong = tester.takeException();
            expect(
              wrong,
              isNull,
              reason: wrong is FlutterError
                  ? '$page\n${wrong.toStringDeep()}'
                  : page,
            );
          }
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }

  Finder field(String words) => find.byWidgetPredicate(
    (v) => v is EditableText && v.controller.text == words,
  );

  testWidgets(
    'an edit survives a resize, is saved from the keyboard, and leaving asks',
    (tester) async {
      window(tester, 390);
      final repo = StintRepository(clock: () => studyMorning);
      await launch(
        tester,
        const StintLaunch(place: Place.tasks, detail: true),
        repo: repo,
      );
      await tester.enterText(
        field('Proof the studio map'),
        'Hang the courtyard map',
      );
      await rest(tester);
      await tester.binding.handlePopRoute();
      await rest(tester);
      expect(find.text(w.discard), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await rest(tester);
      expect(find.text(w.discard), findsNothing);
      tester.view.physicalSize = const Size(1440, 900);
      await rest(tester);
      expect(field('Hang the courtyard map'), findsOneWidget);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await rest(tester);
      expect(repo.snapshot.tasks.first.title.$1, 'Hang the courtyard map');
      await tester.enterText(field('Hang the courtyard map'), 'Unfinished');
      await rest(tester);
      await tester.tap(find.text(w.settings).first);
      await rest(tester);
      await tester.tap(find.text(w.discard).last);
      await rest(tester);
      await rest(tester);
      expect(find.text(w.aboutDetail), findsOneWidget);
      expect(repo.snapshot.tasks.first.title.$1, 'Hang the courtyard map');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a note stands clear of what is at the foot of the page', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      window(tester, width);
      await launch(tester, const StintLaunch(place: Place.tasks));
      await tester.longPress(find.text('Edit the walking route'));
      await rest(tester);
      expect(find.text(w.selected(1)), findsWidgets);
      await tester.tap(
        find.byWidgetPredicate(
          (v) => v is HyperIconButton && v.semanticLabel == w.delete,
        ),
      );
      await rest(tester);
      final note = tester.getRect(find.text(w.deleted(1)));
      expect(note.bottom, lessThan(width < 760 ? 900 - 80 : 900));
      await tester.pump(const Duration(seconds: 10));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a new task slides in over Today and leaves to Tasks', (
    tester,
  ) async {
    window(tester, 390);
    await launch(tester, const StintLaunch());
    await tester.tap(find.bySemanticsLabel(w.newTask).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text(w.todaysPlan), findsOneWidget);
    await rest(tester);
    await tester.binding.handlePopRoute();
    await rest(tester);
    await rest(tester);
    expect(find.text(w.todaysPlan), findsNothing);
    expect(find.byType(HyperSearchField), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a task slides away over the list, still showing itself', (
    tester,
  ) async {
    window(tester, 390);
    await launch(tester, const StintLaunch(place: Place.tasks));
    await tester.tap(find.byType(HyperListTile).first);
    await rest(tester);
    // Only the task's page has tabs.
    final page = find.byType(HyperTabBar);
    expect(page, findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    var edge = -1.0, frames = 0;
    while (page.evaluate().isNotEmpty) {
      expect(find.byType(HyperListTile), findsWidgets);
      final at = tester.getTopLeft(page).dx;
      expect(at, greaterThanOrEqualTo(edge), reason: 'frame $frames');
      edge = at;
      frames++;
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(frames, greaterThan(12));
    expect(edge, greaterThan(300));
    expect(find.byType(HyperListTile), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the team begins where the tabs do, as wide as a page', (
    tester,
  ) async {
    for (final width in [1440.0, 1920.0, 2560.0]) {
      window(tester, width);
      await launch(tester, const StintLaunch(place: Place.projects));
      await tester.tap(find.text(w.team).first);
      await rest(tester);
      final tabs = tester.getRect(find.byType(HyperTabBar));
      final card = tester.getRect(
        find.ancestor(
          of: find.text('Maya Reed'),
          matching: find.byType(HyperListGroup),
        ),
      );
      final page = tester.getRect(find.byType(CustomScrollView).last);
      expect(card.left, tabs.left, reason: '$width');
      expect(
        card.width,
        math.min(hyperPageWidth, page.right - 24 - tabs.left),
        reason: '$width',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('each page keeps its own place', (tester) async {
    window(tester, 390);
    await launch(tester, const StintLaunch());
    double at() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -400),
    );
    await rest(tester);
    final before = at();
    expect(before, greaterThan(200));
    await tester.tap(find.text(w.projects).last);
    await rest(tester);
    expect(at(), 0);
    await tester.tap(find.text(w.today).last);
    await rest(tester);
    expect(at(), before);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a search without a match says so and can be reset', (
    tester,
  ) async {
    window(tester, 390);
    await launch(tester, const StintLaunch(place: Place.tasks));
    await tester.enterText(find.byType(EditableText).first, 'no such task');
    await rest(tester);
    expect(find.text(w.noMatches), findsOneWidget);
    await tester.tap(find.text(w.reset));
    await rest(tester);
    expect(find.text(w.noMatches), findsNothing);
    expect(find.byType(HyperListTile), findsWidgets);
  });

  Rect focused(WidgetTester tester) {
    final node = FocusManager.instance.primaryFocus!;
    final box = node.context!.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  testWidgets('Tab stops at no task behind the floating bar', (tester) async {
    window(tester, 390);
    await launch(tester, const StintLaunch(place: Place.tasks));
    final bar = tester.getRect(find.text('Assistant')).top;
    var lowest = 0.0;
    for (var i = 0; i < 26; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await rest(tester);
      final rect = focused(tester);
      expect(rect.bottom, lessThan(bar), reason: 'stop $i');
      if (rect.bottom > lowest) lowest = rect.bottom;
    }
    // It has come to the rows under the bar, and scrolled.
    expect(lowest, greaterThan(bar - 90));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tab goes down one column of Today, then the next', (
    tester,
  ) async {
    window(tester, 1440);
    await launch(tester, const StintLaunch());
    // The second column begins with the day's plan.
    final second = tester.getRect(find.text(w.todaysPlan)).left - 24;
    final cards = tester.getRect(find.text('Stop')).bottom;
    final columns = <int>[];
    for (var i = 0; i < 40 && columns.length < 14; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await rest(tester);
      final rect = focused(tester);
      if (columns.isEmpty && (rect.left < 280 || rect.top < cards)) continue;
      columns.add(rect.left < second ? 1 : 2);
    }
    expect(columns, containsAll([1, 2]));
    expect(columns, [...columns]..sort());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the rows of a compact Stint stand closer', (tester) async {
    window(tester, 390);
    final heights = <double>[];
    for (final compact in [false, true]) {
      await launch(tester, StintLaunch(place: Place.tasks, compact: compact));
      heights.add(tester.getSize(find.byType(HyperListTile).first).height);
    }
    expect(heights.last, lessThan(heights.first));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('settings change the look, the language and the account', (
    tester,
  ) async {
    window(tester, 1440);
    await launch(tester, const StintLaunch(place: Place.settings));
    BuildContext context(String words) => tester.element(find.text(words));
    Future<void> choose(String row, String value) async {
      await tester.tap(find.text(row));
      await rest(tester);
      await tester.tap(find.text(value).hitTestable().last);
      await rest(tester);
    }

    await tester.tap(find.text(w.appearanceName(Appearance.dark)));
    await rest(tester);
    expect(HyperTheme.of(context(w.aboutDetail)).isDark, isTrue);
    await choose(w.textSize, w.percent(2));
    expect(MediaQuery.textScalerOf(context(w.aboutDetail)).scale(10), 20);
    await choose(w.textSize, w.system);
    await choose(w.languageLabel, StintLanguage.ar.nativeName);
    const ar = StintWords(StintLanguage.ar);
    expect(Directionality.of(context(ar.aboutDetail)), TextDirection.rtl);
    await tester.tap(find.text(ar.signOut));
    await rest(tester);
    await tester.tap(find.text(ar.signOut).hitTestable().last);
    await rest(tester);
    expect(find.text(ar.signedOut), findsOneWidget);
    await tester.tap(find.text(ar.returnToStudio));
    await rest(tester);
    expect(find.text(ar.signedOut), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
