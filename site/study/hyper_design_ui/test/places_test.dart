import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper_design/stint_hyper_design.dart';

void main() {
  const w = StintWords();

  // The timer on Today never settles.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 350));
    }
  }

  Future<StintRepository> launch(
    WidgetTester tester,
    double width,
    String address, {
    StintRepository? repo,
    double height = 900,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    final used = repo ?? StintRepository(clock: () => studyMorning);
    await tester.pumpWidget(
      StintHyperDesign(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('/?$address')),
        repository: used,
      ),
    );
    await rest(tester);
    return used;
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await rest(tester);
  }

  Finder button(String words) => find.widgetWithText(HyperButton, words);

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (v) =>
          v is HyperTextField && (v.labelText == label || v.hintText == label),
    ),
    matching: find.byType(EditableText),
  );

  testWidgets('every place in a phone\'s bar opens with a tap', (tester) async {
    await launch(tester, 402, 'page=today', height: 874);
    int chosen() =>
        tester.widget<HyperScaffold>(find.byType(HyperScaffold)).selectedIndex;
    // From the last to the first as well: each is left and come to twice.
    final order = [...Place.bar, ...Place.bar.reversed];
    for (final place in order) {
      final name = find.text(w.placeShort(place)).hitTestable().last;
      expect(tester.getCenter(name).dy, greaterThan(874 - 90));
      final finger = await tester.startGesture(tester.getCenter(name));
      await tester.pump(const Duration(milliseconds: 60));
      await finger.moveBy(const Offset(3, 1));
      await tester.pump(const Duration(milliseconds: 60));
      await finger.up();
      await rest(tester);
      expect(tester.takeException(), isNull, reason: place.name);
      expect(chosen(), Place.bar.indexOf(place));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the filters go down to a phone\'s edge, boxes under their name',
    (tester) async {
      await launch(tester, 402, 'page=tasks', height: 874);
      await press(
        tester,
        find.byWidgetPredicate(
          (v) => v is HyperIconButton && v.semanticLabel == w.filters,
        ),
      );
      Rect first(Finder of, Finder what) =>
          tester.getRect(find.descendant(of: of, matching: what).first);
      final sheet = first(find.byType(HyperSheet), find.byType(HyperSurface));
      expect(sheet.left, 0);
      expect(sheet.right, 402);
      expect(sheet.bottom, greaterThanOrEqualTo(874));
      final group = find.byType(HyperCheckboxGroup<String>);
      expect(
        first(group, find.byType(HyperSurface)).left,
        closeTo(first(group, find.text(w.project)).left, 0.5),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final width in [402.0, 1440.0, 1920.0, 2560.0]) {
    testWidgets('a task\'s bar is as wide as its form at $width', (
      tester,
    ) async {
      // Its own letters: what stands beside the title is as wide as in use.
      await tester.runAsync(hyperLoadFonts);
      for (final isNew in [false, true]) {
        await launch(tester, width, isNew ? 'page=today' : 'page=detail');
        if (isNew) await press(tester, find.bySemanticsLabel(w.newTask).first);
        final form = tester.getRect(find.byType(HyperTextField).last);
        final save = find.byWidgetPredicate(
          (v) => v is HyperButton && v.semanticLabel == w.save,
        );
        final title = find
            .text(isNew ? w.newTask : w.taskDetail)
            .hitTestable()
            .last;
        final reason = isNew ? 'a new task' : 'a task';
        expect(
          tester.getRect(save).right,
          closeTo(form.right, 0.5),
          reason: reason,
        );
        expect(
          tester.getCenter(title).dx,
          closeTo(form.center.dx, 1),
          reason: reason,
        );
        expect(tester.takeException(), isNull, reason: reason);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final width in [1440.0, 1920.0, 2560.0]) {
    testWidgets('Today, the timesheet and the report keep to 1200 at $width', (
      tester,
    ) async {
      for (final (page, action) in [
        ('today', w.newTask),
        ('time', w.addEntry),
        ('report', w.addEntry),
      ]) {
        await launch(tester, width, 'page=$page');
        final all = find.byWidgetPredicate(
          (v) => v is HyperCard || v is HyperListGroup || v is HyperAccordion,
        );
        final cards = [
          for (final element in all.evaluate())
            tester.getRect(find.byElementPredicate((e) => e == element)),
        ].reduce((a, b) => a.expandToInclude(b));
        final room = math.min(1200, width - 272 - 48);
        expect(cards.width, closeTo(room, 0.01), reason: page);
        expect(
          cards.center.dx,
          closeTo(272 + (width - 272) / 2, 0.01),
          reason: page,
        );
        final button = tester.getCenter(
          find
              .byWidgetPredicate(
                (v) => v is HyperIconButton && v.semanticLabel == action,
              )
              .last,
        );
        expect(cards.right - button.dx, inInclusiveRange(12, 20), reason: page);
        expect(tester.takeException(), isNull, reason: page);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final width in [390.0, 1440.0]) {
    testWidgets('a project moves on and takes a new budget at $width', (
      tester,
    ) async {
      final repo = await launch(tester, width, 'page=project');
      await press(tester, button(w.moveTo(ProjectStage.review)));
      expect(repo.snapshot.plans['guide']!.stage, ProjectStage.review);
      expect(button(w.moveTo(ProjectStage.delivered)), findsOneWidget);
      await tester.enterText(field(w.budgetInHours), '200');
      await rest(tester);
      final plan = repo.snapshot.plans['guide']!;
      expect(plan.budget, 200 * 60);
      expect(find.textContaining('200h'), findsWidgets);
      await tester.enterText(field(w.budgetInHours), 'many');
      await rest(tester);
      expect(find.text(w.budgetError), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a comment is written at $width', (tester) async {
      await launch(tester, width, 'page=comments');
      await tester.enterText(field(w.writeComment), 'The proof is on its way.');
      await rest(tester);
      await press(
        tester,
        find.byWidgetPredicate(
          (v) => v is HyperIconButton && v.semanticLabel == w.send,
        ),
      );
      expect(find.text('The proof is on its way.'), findsOneWidget);
      expect(
        tester.widget<EditableText>(field(w.writeComment)).controller.text,
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the command list opens Time, and an entry is checked, saved and '
      'shown under its day', (tester) async {
    final repo = await launch(tester, 390, 'page=today');
    final before = repo.snapshot.entries.length;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await rest(tester);
    await tester.enterText(find.byType(EditableText).last, w.time);
    await rest(tester);
    await press(tester, find.text(w.time).hitTestable().last);
    await press(tester, find.bySemanticsLabel(w.addEntry).last);
    await press(tester, button(w.addEntry).last);
    expect(find.text(w.noteError), findsWidgets);
    await press(tester, find.byType(HyperDateTimePicker));
    await press(tester, find.text('17').hitTestable().last);
    await press(tester, button('OK'));
    await tester.enterText(field(w.note), 'Sort the plates');
    await rest(tester);
    await press(tester, button(w.addEntry).last);
    expect(repo.snapshot.entries.length, before + 1);
    expect(repo.snapshot.entries.last.date, DateTime(2026, 11, 17));
    expect(find.text('Sort the plates'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tasks are chosen together, deleted and brought back', (
    tester,
  ) async {
    final repo = await launch(tester, 1440, 'page=tasks', height: 2000);
    final before = repo.snapshot.tasks.length;
    await tester.longPress(find.text('Proof the studio map').first);
    await rest(tester);
    await press(tester, find.text('Edit the walking route').first);
    expect(find.text(w.selected(2)), findsWidgets);
    await press(
      tester,
      find.byWidgetPredicate(
        (v) => v is HyperIconButton && v.semanticLabel == w.delete,
      ),
    );
    expect(repo.snapshot.tasks.length, before - 2);
    await press(tester, find.text(w.undo).hitTestable().last);
    expect(repo.snapshot.tasks.length, before);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tasks builds the rows in view and the rest as they scroll in', (
    tester,
  ) async {
    final repo = await launch(tester, 1440, 'page=tasks');
    final rows = (StintController(repo)..data = repo.snapshot).visible;
    Finder row(Task t) => find.text(w.text(t.title));
    final built = rows.where((t) => row(t).evaluate().isNotEmpty).length;
    expect(rows.length, 30);
    expect(built, inInclusiveRange(4, 24), reason: '$built rows built');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed read is tried again, a slow one waits, and an empty '
      'Today says so', (tester) async {
    await launch(
      tester,
      800,
      'page=tasks',
      repo: StintRepository(failNext: true),
    );
    expect(find.text(w.loadError), findsOneWidget);
    await press(tester, button('Try again'));
    expect(find.text('Proof the studio map'), findsOneWidget);
    // The app's own store, which is slow on this address.
    await tester.pumpWidget(
      StintHyperDesign(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('/?page=tasks&state=loading')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(HyperSpinner), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await rest(tester);
    expect(find.text('Proof the studio map'), findsOneWidget);
    await launch(tester, 800, 'page=today', repo: StintRepository(empty: true));
    // Up next and later this week.
    expect(find.text(w.allClear), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('the tour walks its four stops at $width', (tester) async {
      await launch(tester, width, 'page=settings');
      await press(tester, find.text(w.takeTour));
      for (final (i, (_, words)) in w.tour.indexed) {
        expect(find.text(words), findsOneWidget, reason: '$i');
        await press(
          tester,
          find
              .descendant(
                of: find.ancestor(
                  of: find.text(words),
                  matching: find.byType(FocusScope),
                ),
                matching: find.byType(HyperButton),
              )
              .hitTestable()
              .last,
        );
      }
      expect(find.text(w.tour.last.$2), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
