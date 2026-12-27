import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

void main() {
  const w = StintWords();

  testWidgets('the timer, its menu and the plan update one workspace', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.reset);
    var now = studyMorning;
    final repo = StintRepository(clock: () => now);
    await tester.pumpWidget(StintHyperDesign(repository: repo));
    // The timer never settles.
    Future<void> rest() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
    }

    await rest();
    expect(find.text('01:42:00'), findsOneWidget);
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:42:02'), findsOneWidget);

    Future<void> press(Finder finder) async {
      await tester.tap(finder);
      await rest();
    }

    await press(find.text(w.switchTask));
    // The menu opens from the button's start: its words stand 20 inside.
    expect(
      tester
          .getRect(find.text('Edit the walking route').hitTestable().first)
          .left,
      closeTo(
        tester.getRect(find.widgetWithText(HyperButton, w.switchTask)).left +
            20,
        1,
      ),
    );
    await press(find.text('Edit the walking route').hitTestable().first);
    expect(repo.snapshot.timer?.taskId, 'ST-102');
    await press(find.text(w.stopTimer));
    expect(repo.snapshot.timer, isNull);
    await press(find.text(w.startTimer));
    await press(find.text('Proof the studio map').hitTestable().first);
    expect(repo.snapshot.timer?.taskId, 'ST-101');

    await press(
      find.descendant(
        of: find.byKey(const ValueKey('task-row-ST-102')),
        matching: find.byType(HyperCheckbox),
      ),
    );
    expect(
      repo.snapshot.tasks.singleWhere((t) => t.id == 'ST-102').done,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  Future<void> onAPhone(
    WidgetTester tester, {
    StintLanguage language = StintLanguage.en,
    Place place = Place.today,
  }) async {
    tester.view.devicePixelRatio = 1;
    // A little wider than most: a test draws a wide box for a Chinese letter.
    tester.view.physicalSize = const Size(460, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintHyperDesign(
        launch: StintLaunch.fromUri(
          Uri(queryParameters: {'page': place.name, 'lang': language.name}),
        ),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('in Chinese the hours of the week end their line before the '
      'slash', (tester) async {
    await onAPhone(tester, language: StintLanguage.zh);
    final line = tester.renderObject<RenderParagraph>(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is RichText && widget.text.toPlainText().contains('/'),
          )
          .first,
    );
    final words = line.text.toPlainText();
    double top(int at) => line
        .getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + 1),
        )
        .first
        .top;
    final slash = words.indexOf('/');
    expect(top(0), top(slash - 3), reason: words);
    expect(top(slash), top(words.length - 1), reason: words);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the panel for commands is glass over the picture of Today '
      'alone', (tester) async {
    for (final place in [Place.today, Place.tasks]) {
      await onAPhone(tester, place: place);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final colors = HyperTheme.of(
        tester.element(find.text(w.findCommand).last),
      ).colors;
      expect(colors.isScene, place == Place.today, reason: place.name);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
