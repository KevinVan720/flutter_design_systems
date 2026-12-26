import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';

void main() {
  const w = StintWords();

  // The timer on Today never settles.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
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
      StintOneDesign(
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

  Finder button(String words) => find.widgetWithText(OneButton, words);

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (v) =>
          v is OneTextField &&
          [v.labelText, v.hintText, v.semanticLabel].contains(label),
    ),
    matching: find.byType(EditableText),
  );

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
          (v) => v is OneFieldButton && v.semanticLabel == w.send,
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
    await press(tester, find.byType(OneDateTimePicker));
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
        (v) => v is OneIconButton && v.semanticLabel == w.delete,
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
      StintOneDesign(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('/?page=tasks&state=loading')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(OneSpinner), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await rest(tester);
    expect(find.text('Proof the studio map'), findsOneWidget);
    await launch(tester, 800, 'page=today', repo: StintRepository(empty: true));
    expect(find.text(w.allClear), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on a phone a page slides away as it is closed, words and all', (
    tester,
  ) async {
    final back = find.byWidgetPredicate(
      (v) => v is OneIconButton && v.semanticLabel == 'Back',
    );
    for (final (address, words) in [
      ('page=detail', w.taskDetail),
      ('page=project', 'Field guide'),
      ('page=settings', w.weekTarget),
    ]) {
      await launch(tester, 390, address);
      if (address == 'page=settings') {
        await press(tester, find.text(words).first);
      }
      await rest(tester);
      expect(find.byType(OnePage), findsOneWidget, reason: address);
      await tester.tap(back.hitTestable());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final pages = find.byType(OnePage);
      expect(pages, findsNWidgets(2), reason: address);
      expect(
        tester.getTopLeft(pages.last).dx,
        inExclusiveRange(10, 380),
        reason: address,
      );
      expect(
        find.descendant(of: pages.last, matching: find.text(words)),
        findsWidgets,
        reason: address,
      );
      if (address != 'page=settings') {
        // Another place may open while it is still on its way.
        OneScaffold shell() => tester.widget(find.byType(OneScaffold));
        final time = shell().destinations.indexWhere(
          (place) => place.label == w.placeShort(Place.time),
        );
        shell().onDestinationSelected(time);
        await rest(tester);
        expect(shell().selectedIndex, time, reason: address);
      }
      await rest(tester);
      expect(pages, findsOneWidget, reason: address);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('the tour walks its four stops at $width', (tester) async {
      await launch(tester, width, 'page=settings');
      await press(tester, find.text(w.about).first);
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
                matching: find.byType(OneButton),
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
