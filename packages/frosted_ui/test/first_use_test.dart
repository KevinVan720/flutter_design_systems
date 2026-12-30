// The first drawing of every kind of glass and of what lies on it, unseen, before
// the first touch.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/first_use.dart';
import 'package:frosted_ui/src/frosted/parts/plain_web.dart';
import 'package:ui_core/ui_core.dart';

void _turnOn() {
  FrostedFirstUse.isOn = true;
  addTearDown(() => FrostedFirstUse.isOn = false);
}

Widget _app(Brightness brightness, {VoidCallback? onPressed}) =>
    RepaintBoundary(
      key: const Key('window'),
      child: FrostedApp(
        debugShowCheckedModeBanner: false,
        brightness: brightness,
        home: FrostedScaffold(
          topBar: const FrostedAppBar(title: Text('Today')),
          body: Center(
            child: FrostedButton(
              onPressed: onPressed ?? () {},
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );

/// Whether something lies over the app.
bool _draws(WidgetTester tester) =>
    tester
        .widget<Stack>(
          find
              .descendant(
                of: find.byType(RawDrawAhead),
                matching: find.byType(Stack),
              )
              .first,
        )
        .children
        .length >
    1;

Future<void> _frame(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 16));

/// Frames until it draws.
Future<void> _untilItDraws(WidgetTester tester) async {
  for (var i = 0; i < 80 && !_draws(tester); i++) {
    await _frame(tester);
  }
  expect(_draws(tester), isTrue);
}

Future<Uint8List> _seen(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('window')),
  );
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;
}

int _apart(Uint8List a, Uint8List b) {
  var most = 0;
  for (var i = 0; i < a.length; i++) {
    most = math.max(most, (a[i] - b[i]).abs());
  }
  return most;
}

void main() {
  setUp(() {
    RawBackdropScope.debugShares = true;
    frostedOnWeb = true;
  });
  tearDown(() {
    RawBackdropScope.debugShares = null;
    frostedOnWeb = kIsWeb;
  });

  void phone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(402, 780)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('a test sees the app alone', (tester) async {
    phone(tester);
    await tester.pumpWidget(_app(Brightness.light));
    await tester.pumpAndSettle();
    expect(_draws(tester), isFalse);
  });

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: it draws each piece too faint to be seen, '
        'and ends', (tester) async {
      phone(tester);
      await tester.pumpWidget(_app(brightness));
      await tester.pumpAndSettle();
      final before = await _seen(tester);
      await tester.pumpWidget(const SizedBox());
      _turnOn();
      await tester.pumpWidget(_app(brightness));
      await _untilItDraws(tester);
      var drawn = 0;
      while (drawn < 400 && _draws(tester)) {
        if (drawn++ % 2 == 1) {
          expect(
            _apart(before, await _seen(tester)),
            lessThanOrEqualTo(3),
            reason: 'frame $drawn',
          );
        }
        await _frame(tester);
      }
      expect(tester.takeException(), isNull);
      expect(drawn, inInclusiveRange(40, 200), reason: 'two frames for each');
      await tester.pumpAndSettle();
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });
  }

  testWidgets('a finger goes first, and what it touches answers', (
    tester,
  ) async {
    phone(tester);
    _turnOn();
    var taps = 0;
    await tester.pumpWidget(_app(Brightness.light, onPressed: () => taps++));
    await _untilItDraws(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Save')),
    );
    await _frame(tester);
    await _frame(tester);
    expect(_draws(tester), isFalse);
    await finger.up();
    expect(taps, 1);
    await _untilItDraws(tester);
  });
}
