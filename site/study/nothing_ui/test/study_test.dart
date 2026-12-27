import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_nothing/stint_nothing.dart';

void main() {
  const w = StintWords();

  void window(WidgetTester tester, double width) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
  }

  // The running timer never settles.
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
      StintNothing(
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
            'settings',
            'assistant',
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
      await tester.tap(find.text(w.discard));
      await rest(tester);
      // Flutter 3.47 loses one frame's semantics where a page has moved while
      // a dialog blocked it, and has them again in the next; 3.50 does not.
      if (FlutterVersion.version?.startsWith('3.47.') ?? false) {
        expect(tester.takeException(), anyOf(isNull, isA<TypeError>()));
      }
      await rest(tester);
      expect(find.text(w.aboutDetail), findsOneWidget);
      expect(repo.snapshot.tasks.first.title.$1, 'Hang the courtyard map');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a toast stands above the foot of the page', (tester) async {
    for (final width in [390.0, 1440.0]) {
      window(tester, width);
      await launch(tester, const StintLaunch(place: Place.tasks, detail: true));
      await tester.enterText(field('Proof the studio map'), 'Hang the map');
      await rest(tester);
      await tester.tap(find.text(w.save).last);
      await rest(tester);
      final toast = tester.getRect(find.text(w.saved));
      final foot = tester.getRect(find.text(w.save).last);
      expect(toast.bottom, lessThan(foot.top - 8), reason: '$width');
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
    await tester.tap(find.text(w.cancel).last);
    await rest(tester);
    expect(find.text(w.todaysPlan), findsNothing);
    expect(find.byType(NothingSearchField), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a task on a phone goes back the way it came', (tester) async {
    window(tester, 390);
    await launch(tester, const StintLaunch(place: Place.tasks));
    await tester.tap(find.text('Proof the studio map').last);
    await rest(tester);
    expect(find.text(w.details), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Both show for a moment, and no row is marked as open.
    expect(find.text(w.details), findsWidgets);
    expect(find.byType(NothingSearchField), findsOneWidget);
    final row = find.byWidgetPredicate(
      (part) => part is NothingListTile && part.selected,
    );
    expect(row, findsNothing);
    await rest(tester);
    expect(find.text(w.details), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each page keeps its own place, and Settings goes back on a '
      'phone', (tester) async {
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
    await tester.tap(find.bySemanticsLabel(w.settings).first);
    await rest(tester);
    expect(at(), 0);
    // Settings has no place in a phone's bar, so the bar is away.
    expect(find.semantics.byLabel(w.today), findsNothing);
    await tester.tap(find.bySemanticsLabel('Back'));
    await rest(tester);
    expect(at(), before);
    expect(find.bySemanticsLabel(w.today), findsWidgets);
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
    expect(find.byType(NothingListTile), findsWidgets);
  });

  testWidgets('on a phone the week and the average day share a line until the '
      'text is large', (tester) async {
    for (final width in [360.0, 402.0, 430.0]) {
      for (final scale in [1.0, 1.3, 1.5, 2.0]) {
        window(tester, width);
        await launch(
          tester,
          StintLaunch.fromUri(
            Uri(queryParameters: {'page': 'report', 'scale': '$scale'}),
          ),
        );
        Rect card(String words) => tester.getRect(
          find
              .ancestor(
                of: find.text(words),
                matching: find.byType(NothingCard),
              )
              .first,
        );
        final week = card(w.weekTotal), day = card(w.averageDay);
        final held = card(w.withinEstimate);
        final where = '$width wide, $scale';
        expect(held.top, greaterThan(day.bottom), reason: where);
        expect(held.left, week.left, reason: where);
        if (scale < 1.5) {
          expect(day.top, week.top, reason: where);
          expect(day.height, week.height, reason: where);
          expect(day.width, moreOrLessEquals(week.width), reason: where);
          expect(day.right, moreOrLessEquals(held.right), reason: where);
        } else {
          expect(day.top, greaterThan(week.bottom), reason: where);
          expect(day.width, held.width, reason: where);
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the weekly target stands clear of its name in large text', (
    tester,
  ) async {
    window(tester, 402);
    for (final language in StintLanguage.values) {
      final words = StintWords(language);
      await launch(
        tester,
        StintLaunch.fromUri(
          Uri(
            queryParameters: {
              'page': 'settings',
              'lang': language.name,
              'scale': '2',
            },
          ),
        ),
      );
      final name = find.text(words.weekTarget, skipOffstage: false);
      await tester.ensureVisible(name);
      await rest(tester);
      final value = tester.getRect(find.text(words.duration(20 * 60)).first);
      final at = tester.getRect(name);
      final besides = value.top < at.bottom && at.top < value.bottom;
      final apart = value.left > at.left
          ? value.left - at.right
          : at.left - value.right;
      expect(!besides || apart >= 12, isTrue, reason: language.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('settings change the look, the language and the account', (
    tester,
  ) async {
    window(tester, 1440);
    await launch(tester, const StintLaunch(place: Place.settings));
    BuildContext context(String words) => tester.element(find.text(words));
    await tester.tap(find.text(w.appearanceName(Appearance.dark)));
    await rest(tester);
    expect(NothingTheme.of(context(w.aboutDetail)).isDark, isTrue);
    await tester.tap(find.text(w.percent(2)));
    await rest(tester);
    expect(MediaQuery.textScalerOf(context(w.aboutDetail)).scale(10), 20);
    await tester.tap(find.text(w.system).last);
    await rest(tester);
    await tester.tap(find.text(StintLanguage.en.nativeName));
    await rest(tester);
    await tester.tap(find.text(StintLanguage.ar.nativeName).last);
    await rest(tester);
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
