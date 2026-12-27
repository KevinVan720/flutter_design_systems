import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';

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
      StintOneDesign(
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
      await tester.tap(
        find.byWidgetPredicate(
          (v) => v is OneIconButton && v.semanticLabel == w.settings,
        ),
      );
      await rest(tester);
      await tester.tap(find.text(w.discard).last);
      await rest(tester);
      await rest(tester);
      expect(find.text(w.languageLabel), findsOneWidget);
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
          (v) => v is OneIconButton && v.semanticLabel == w.delete,
        ),
      );
      await rest(tester);
      final note = tester.getRect(find.text(w.deleted(1)));
      expect(note.bottom, lessThan(width < 760 ? 900 - 80 : 900));
      await tester.pump(const Duration(seconds: 10));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a new task slides in over Today and leaves to Today', (
    tester,
  ) async {
    window(tester, 390);
    await launch(tester, const StintLaunch());
    await tester.tap(find.bySemanticsLabel(w.newTask).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const ValueKey('today-timer-card')), findsWidgets);
    await rest(tester);
    await tester.binding.handlePopRoute();
    await rest(tester);
    await rest(tester);
    expect(find.byKey(const ValueKey('today-timer-card')), findsOneWidget);
    expect(find.byType(OneSliverListGroup), findsNothing);
    await tester.pumpWidget(const SizedBox());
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
    await tester.tap(find.bySemanticsLabel(w.search).first);
    await rest(tester);
    await tester.enterText(find.byType(EditableText).first, 'no such task');
    await rest(tester);
    expect(find.text(w.noMatches), findsOneWidget);
    await tester.tap(find.text(w.reset));
    await rest(tester);
    expect(find.text(w.noMatches), findsNothing);
    expect(find.byType(OneListTile), findsWidgets);
  });

  testWidgets('settings change the look, the language and the account', (
    tester,
  ) async {
    window(tester, 1440);
    await launch(tester, const StintLaunch(place: Place.settings));
    BuildContext context(String words) =>
        tester.element(find.text(words).first);
    await tester.tap(find.text(w.appearanceName(Appearance.night)).last);
    await rest(tester);
    expect(OneTheme.of(context(w.weekTarget)).isDark, isTrue);
    final size = tester.getRect(find.byType(OneSlider));
    await tester.tapAt(size.centerRight - const Offset(8, 0));
    await rest(tester);
    expect(MediaQuery.textScalerOf(context(w.weekTarget)).scale(10), 20);
    await tester.tapAt(tester.getRect(find.byType(OneSlider)).centerLeft);
    await rest(tester);
    await tester.tap(find.text(w.languageLabel));
    await rest(tester);
    await tester.tap(find.text(StintLanguage.ar.nativeName).last);
    await rest(tester);
    const ar = StintWords(StintLanguage.ar);
    expect(Directionality.of(context(ar.weekTarget)), TextDirection.rtl);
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
