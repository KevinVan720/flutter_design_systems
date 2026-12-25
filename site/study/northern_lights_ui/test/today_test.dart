import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show auroraLoadFonts;
import 'package:stint_core/stint_core.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/today_alignment.dart';

void main() {
  checkTodayAlignment(
    hero: TodayHero.centredStrip,
    hasTimerLamp: false,
    loadFonts: auroraLoadFonts,
    app: (launch, repository) =>
        StintNorthernLights(launch: launch, repository: repository),
  );
  const w = StintWords();

  testWidgets('the timer, its menu and the plan update one workspace', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 960);
    addTearDown(tester.view.reset);
    var now = studyMorning;
    final repo = StintRepository(clock: () => now);
    await tester.pumpWidget(StintNorthernLights(repository: repo));
    // The running panel's light never settles.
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
    await press(find.text('Edit the walking route').hitTestable().last);
    expect(repo.snapshot.timer?.taskId, 'ST-102');
    await press(find.text(w.stopTimer));
    expect(repo.snapshot.timer, isNull);
    await press(find.text(w.startTimer));
    await press(find.text('Proof the studio map').hitTestable().last);
    expect(repo.snapshot.timer?.taskId, 'ST-101');

    final row = find.byKey(const ValueKey('plan-ST-102'));
    await press(
      find.descendant(of: row, matching: find.text('Edit the walking route')),
    );
    expect(
      repo.snapshot.tasks.singleWhere((t) => t.id == 'ST-102').done,
      isTrue,
    );
    expect(
      tester.getSemantics(row),
      isSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
