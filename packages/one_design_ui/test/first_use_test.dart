// What a first page needs is drawn ahead, unseen, before the first touch.
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui/src/first_use.dart';

import 'support.dart';

void _turnOn() {
  OneFirstUse.isOn = true;
  addTearDown(() => OneFirstUse.isOn = false);
}

/// Whether something lies over the app.
bool _draws(WidgetTester tester) => tester
    .widget<Stack>(
      find
          .descendant(
            of: find.byType(OneFirstUse),
            matching: find.byType(Stack),
          )
          .first,
    )
    .children
    .skip(1)
    .isNotEmpty;

Future<void> _frame(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 16));

/// Frames until it draws.
Future<void> _untilItDraws(WidgetTester tester) async {
  for (var i = 0; i < 80 && !_draws(tester); i++) {
    await _frame(tester);
  }
  expect(_draws(tester), isTrue);
}

void main() {
  testWidgets('a test sees the app alone', (tester) async {
    await show(tester, const Text('Page'));
    expect(_draws(tester), isFalse);
    await clear(tester);
  });

  testWidgets('it draws each piece too faint to be seen, and ends', (
    tester,
  ) async {
    const page = SizedBox(
      width: 370,
      height: 700,
      child: OneGlowGround(glow: OneGlow(), child: Text('Page')),
    );
    await show(tester, page);
    final before = await seen(tester);
    _turnOn();
    await show(tester, page, settle: false);
    await _untilItDraws(tester);
    var drawn = 0;
    while (drawn < 400 && _draws(tester)) {
      if (drawn++ % 2 == 0) {
        expect(
          changed(
            tester,
            before,
            await seen(tester),
            Offset.zero & tester.view.physicalSize,
            least: 9,
          ),
          0,
          reason: 'frame $drawn',
        );
      }
      await _frame(tester);
    }
    expect(tester.takeException(), isNull);
    expect(drawn, inInclusiveRange(12, 24), reason: 'two frames for each');
    // The bars let the page through by then.
    for (var i = 0; i < 20; i++) {
      await _frame(tester);
    }
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    await clear(tester);
  });

  testWidgets('a finger goes first, and what it touches answers', (
    tester,
  ) async {
    _turnOn();
    var taps = 0;
    await show(
      tester,
      OneButton.primary(onPressed: () => taps++, child: const Text('Save')),
      settle: false,
    );
    await _untilItDraws(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Save')),
    );
    await _frame(tester);
    await _frame(tester);
    expect(_draws(tester), isFalse);
    await finger.up();
    expect(taps, 1);
    for (var i = 0; i < 20; i++) {
      await _frame(tester);
      expect(_draws(tester), isFalse);
    }
    await _untilItDraws(tester);
    await clear(tester);
  });

  testWidgets('without glass it blurs nothing', (tester) async {
    _turnOn();
    await show(
      tester,
      const Text('Page'),
      feel: const OneFeel(glass: OneGlass.solid),
      settle: false,
    );
    await _untilItDraws(tester);
    while (_draws(tester)) {
      expect(find.byType(BackdropFilter), findsNothing);
      await _frame(tester);
    }
    await clear(tester);
  });
}
