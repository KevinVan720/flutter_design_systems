import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_backlit/stint_backlit.dart';

void main() {
  const w = StintWords();

  void window(WidgetTester tester, double width) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
  }

  // A running panel's light never settles.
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
      StintBacklit(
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
      await tester.tap(find.text(w.discard));
      await rest(tester);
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
    await tester.tap(find.text(w.place(Place.tasks)).last);
    await rest(tester);
    expect(at(), 0);
    await tester.tap(find.text(w.today).last);
    await rest(tester);
    expect(at(), before);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on a phone Settings opens from Today and goes back there', (
    tester,
  ) async {
    window(tester, 390);
    await launch(tester, const StintLaunch());
    expect(find.text(w.placeShort(Place.settings)), findsNothing);
    for (final back in [
      () => tester.tap(find.bySemanticsLabel(w.back)),
      tester.binding.handlePopRoute,
    ]) {
      await tester.tap(find.bySemanticsLabel(w.settings));
      await rest(tester);
      expect(find.text(w.preferences), findsOneWidget);
      await back();
      await rest(tester);
      expect(find.text(w.greeting), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the one button beside the field speaks, sends and stops', (
    tester,
  ) async {
    for (final width in [390.0, 1440.0]) {
      window(tester, width);
      await launch(tester, const StintLaunch(place: Place.assistant));
      expect(find.bySemanticsLabel(w.speak), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'How was the week?');
      await rest(tester);
      expect(find.bySemanticsLabel(w.speak), findsNothing);
      await tester.tap(find.bySemanticsLabel(w.send));
      await rest(tester);
      expect(find.text('How was the week?'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(w.stopTimer));
      await rest(tester);
      expect(find.bySemanticsLabel(w.speak), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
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
    expect(find.byType(BacklitListTile), findsWidgets);
  });

  testWidgets('settings change the look, the language and the account', (
    tester,
  ) async {
    window(tester, 1440);
    await launch(tester, const StintLaunch(place: Place.settings));
    BuildContext context(String words) => tester.element(find.text(words));
    await tester.tap(find.text(w.appearanceName(Appearance.night)));
    await rest(tester);
    expect(BacklitTheme.of(context(w.aboutDetail)).isDark, isTrue);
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
