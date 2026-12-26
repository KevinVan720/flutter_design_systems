import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_ui/hyper_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_hyper/stint_hyper.dart';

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
    await tester.pumpWidget(StintHyper(repository: repo));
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
}
