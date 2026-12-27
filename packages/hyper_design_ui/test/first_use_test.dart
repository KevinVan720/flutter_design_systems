// The first drawing of every kind of glass, unseen, before the first touch.
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/first_use.dart';

import 'support.dart';

const _sky = HyperBackdrop(
  shade: Color(0xFF2B5C98),
  picture: ColoredBox(color: Color(0xFF7FA6D8)),
);

void _turnOn() {
  HyperFirstUse.isOn = true;
  addTearDown(() => HyperFirstUse.isOn = false);
}

/// Whether something lies over the app.
bool _draws(WidgetTester tester) => tester
    .widget<Stack>(
      find
          .descendant(
            of: find.byType(HyperFirstUse),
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
      child: HyperScene(backdrop: _sky, child: Text('Page')),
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
    expect(drawn, inInclusiveRange(60, 140), reason: 'two frames for each');
    await _frame(tester);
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
      HyperButton.primary(onPressed: () => taps++, child: const Text('Save')),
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
      feel: const HyperFeel(glass: HyperGlass.off),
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
