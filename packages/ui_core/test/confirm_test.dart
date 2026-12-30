// Confirmations nobody gives by accident: a knob slid to the end, a button
// held until it is full, and the way there without either.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late RawConfirmDetails details;
  late int confirmed;
  setUp(() => confirmed = 0);
  void count() => confirmed++;

  Widget draw(BuildContext context, RawConfirmDetails d) {
    details = d;
    return const SizedBox(width: 300, height: 50);
  }

  Widget slide({
    RawConfirmCallback? onConfirm,
    bool enabled = true,
    RawConfirmErrorCallback? onError,
    TextDirection direction = TextDirection.ltr,
    bool reader = false,
    bool still = false,
  }) => harness(
    textDirection: direction,
    accessibleNavigation: reader,
    reduceMotion: still,
    Center(
      child: SizedBox(
        width: 300,
        child: RawSlideToConfirm(
          label: 'Slide to pay',
          doneLabel: 'Paid',
          onConfirm: enabled ? onConfirm ?? count : null,
          onError: onError,
          thumbExtent: 50,
          builder: draw,
        ),
      ),
    ),
  );

  Widget hold({
    RawConfirmCallback? onConfirm,
    bool enabled = true,
    bool still = false,
  }) => harness(
    reduceMotion: still,
    Center(
      child: RawHoldToConfirm(
        label: 'Hold to delete',
        onConfirm: enabled ? onConfirm ?? count : null,
        builder: draw,
      ),
    ),
  );

  final track = find.byType(RawSlideToConfirm);
  // The middle of the knob at the start, and of the place at the end.
  Offset knob(WidgetTester tester) =>
      tester.getRect(track).centerLeft + const Offset(25, 0);
  Offset end(WidgetTester tester) =>
      tester.getRect(track).centerRight - const Offset(25, 0);

  group('slide', () {
    testWidgets('takes the width it is given, and 320 in a row', (
      tester,
    ) async {
      final slide = RawSlideToConfirm(
        label: 'Slide to pay',
        onConfirm: count,
        thumbExtent: 50,
        builder: (context, details) =>
            const SizedBox(width: 90, height: 50, child: Text('Slide to pay')),
      );
      await tester.pumpWidget(
        harness(
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: slide,
            ),
          ),
        ),
      );
      expect(tester.getSize(track), const Size(500, 50));
      await tester.pumpWidget(harness(Center(child: Row(children: [slide]))));
      expect(tester.getSize(track), const Size(320, 50));
    });

    testWidgets('goes with the finger and confirms where it is let go at the '
        'end', (tester) async {
      await tester.pumpWidget(slide());
      final finger = await tester.startGesture(knob(tester));
      await finger.moveBy(const Offset(125, 0));
      await tester.pump();
      expect(details.progress, closeTo(.5, .001));
      expect(details.states, contains(WidgetState.pressed));
      await finger.moveBy(const Offset(125, 0));
      await tester.pump();
      expect(confirmed, 0, reason: 'still held');
      await finger.up();
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(details.state, RawWorkState.done);
      expect(details.label, 'Paid');
      expect(details.progress, 1);
      // Done stays done.
      await tester.drag(track, const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('let go too early, it goes back', (tester) async {
      await tester.pumpWidget(slide());
      await tester.dragFrom(knob(tester), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(confirmed, 0);
    });

    testWidgets('thrown past the middle it confirms, before it not', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      await tester.flingFrom(knob(tester), const Offset(100, 0), 2000);
      await tester.pumpAndSettle();
      expect(confirmed, 0);
      await tester.flingFrom(knob(tester), const Offset(170, 0), 2000);
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('a drag beside the knob moves nothing', (tester) async {
      await tester.pumpWidget(slide());
      await tester.dragFrom(
        knob(tester) + const Offset(60, 0),
        const Offset(180, 0),
      );
      await tester.pumpAndSettle();
      expect(confirmed, 0);
      expect(details.progress, 0);
    });

    testWidgets('a press on the track shows the knob and confirms nothing', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      for (final at in [tester.getCenter(track), end(tester)]) {
        await tester.tapAt(at);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        expect(details.states, contains(WidgetState.pressed));
        expect(details.progress, inExclusiveRange(.02, .13));
        expect(details.isArmed, isFalse);
        // A second press follows at once, as a double click's does.
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(details.states, isNot(contains(WidgetState.pressed)));
        expect(details.progress, 0);
        expect(confirmed, 0);
      }
      // Taken while it stands out, the knob goes with the hand.
      await tester.tapAt(tester.getCenter(track));
      await tester.pump(const Duration(milliseconds: 60));
      final hand = await tester.startGesture(knob(tester));
      await hand.moveBy(const Offset(125, 0));
      await tester.pump(const Duration(milliseconds: 400));
      expect(details.states, contains(WidgetState.pressed));
      expect(details.progress, greaterThan(.45));
      await hand.up();
      await tester.pumpAndSettle();
      expect(details.progress, 0);
    });

    testWidgets('a press on the track under Reduce Motion: the knob shows, and '
        'stays', (tester) async {
      await tester.pumpWidget(slide(still: true));
      await tester.tapAt(tester.getCenter(track));
      await tester.pump();
      expect(details.states, contains(WidgetState.pressed));
      expect(details.progress, 0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(details.progress, 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(details.states, isNot(contains(WidgetState.pressed)));
    });

    testWidgets('let go too early under Reduce Motion, it is at its start at '
        'once', (tester) async {
      await tester.pumpWidget(slide(still: true));
      final finger = await tester.startGesture(knob(tester));
      await finger.moveBy(const Offset(40, 0));
      await finger.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(details.progress, greaterThan(.2));
      await finger.up();
      await tester.pump();
      expect(details.progress, 0);
    });

    testWidgets('a press on the track leaves the knob where the keys have '
        'brought it', (tester) async {
      await tester.pumpWidget(slide());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      final help = details.label;
      expect(help, isNot('Slide to pay'));
      await tester.tapAt(tester.getCenter(track));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      expect(details.progress, 1);
      expect(details.label, help);
      expect(confirmed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('a mouse sees that the track takes a press and the knob a '
        'hand, closed from the press to the drop', (tester) async {
      await tester.pumpWidget(slide());
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      final mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        pointer: 1,
      );
      await mouse.addPointer(location: tester.getCenter(track));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.click);
      await mouse.moveTo(knob(tester));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grab);
      await mouse.down(knob(tester));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.grabbing, reason: 'pressed');
      for (var i = 0; i < 4; i++) {
        // Off the knob before the frame that brings it there.
        await mouse.moveBy(const Offset(40, 0));
        expect(cursor(), SystemMouseCursors.grabbing, reason: 'move $i');
        await tester.pump();
        expect(cursor(), SystemMouseCursors.grabbing, reason: 'frame $i');
      }
      await mouse.up();
      await tester.pump();
      expect(cursor(), isNot(SystemMouseCursors.grabbing));
      await tester.pumpAndSettle();
      expect(cursor(), SystemMouseCursors.click);
    });

    testWidgets('right to left it starts at the right', (tester) async {
      await tester.pumpWidget(slide(direction: TextDirection.rtl));
      await tester.dragFrom(end(tester), const Offset(-250, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('a press on the knob and one at the end confirm', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      await tester.tapAt(end(tester));
      await tester.pumpAndSettle();
      expect(details.isArmed, isFalse);
      await tester.tapAt(knob(tester));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(details.isArmed, isTrue);
      expect(details.progress, closeTo(.1, .01));
      expect(confirmed, 0);
      await tester.tapAt(end(tester));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('two presses on the knob confirm nothing, nor does holding '
        'it', (tester) async {
      await tester.pumpWidget(slide());
      await tester.tapAt(knob(tester));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tapAt(knob(tester) + const Offset(20, 0));
      await tester.pumpAndSettle();
      expect(details.isArmed, isFalse);
      expect(details.progress, 0);
      final finger = await tester.startGesture(knob(tester));
      await tester.pump(const Duration(seconds: 8));
      expect(details.progress, 0);
      await finger.up();
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(confirmed, 0);
    });

    testWidgets('five seconds without the second press take it back', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      await tester.tapAt(knob(tester));
      await tester.pump(const Duration(milliseconds: 4900));
      expect(details.isArmed, isTrue);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(details.isArmed, isFalse);
      expect(details.progress, 0);
    });

    testWidgets('keys: the arrows move it, End alone confirms nothing, Enter '
        'does at the end only', (tester) async {
      await tester.pumpWidget(slide());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(details.states, contains(WidgetState.focused));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(details.progress, closeTo(.2, .001));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(details.progress, 1);
      expect(details.label, 'Press Enter to confirm');
      expect(confirmed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(details.label, 'Slide to pay');
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('left by the keyboard, it goes back', (tester) async {
      await tester.pumpWidget(slide());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(details.label, 'Slide to pay');
    });

    testWidgets('a screen reader presses it, then Confirm', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slide(reader: true));
      final node = tester.getSemantics(find.bySemanticsLabel('Slide to pay'));
      expect(
        node,
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Confirm'), findsNothing);
      semanticsOwner().performAction(node.id, SemanticsAction.tap);
      await tester.pump();
      // It has its own time to get there.
      await tester.pump(const Duration(seconds: 30));
      final confirm = tester.getSemantics(find.bySemanticsLabel('Confirm'));
      semanticsOwner().performAction(confirm.id, SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(find.bySemanticsLabel('Paid'), findsOne);
      handle.dispose();
    });

    testWidgets('a Future: working, then done', (tester) async {
      final work = Completer<void>();
      await tester.pumpWidget(slide(onConfirm: () => work.future));
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pump();
      expect(details.state, RawWorkState.working);
      expect(details.label, 'Working');
      await tester.pumpAndSettle();
      expect(details.progress, 1);
      work.complete();
      await tester.pump();
      await tester.pump();
      expect(details.state, RawWorkState.done);
    });

    testWidgets('one that fails goes back, and can be tried again', (
      tester,
    ) async {
      Object? heard;
      var fails = true;
      await tester.pumpWidget(
        slide(
          onConfirm: () async {
            if (fails) throw StateError('offline');
            confirmed++;
          },
          onError: (error, _) => heard = error,
        ),
      );
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pump();
      expect(heard, isStateError);
      expect(details.state, RawWorkState.failed);
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      await tester.pump(const Duration(seconds: 3));
      expect(details.state, RawWorkState.waiting);
      expect(details.label, 'Slide to pay');
      fails = false;
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('without onError a failure is reported', (tester) async {
      await tester.pumpWidget(slide(onConfirm: () => throw StateError('no')));
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('taken away while it works, it says nothing', (tester) async {
      final work = Completer<void>();
      await tester.pumpWidget(slide(onConfirm: () => work.future));
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      work.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a finger that the system takes away at the end confirms '
        'nothing', (tester) async {
      await tester.pumpWidget(slide());
      final finger = await tester.startGesture(knob(tester));
      for (var i = 0; i < 25; i++) {
        await finger.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(details.progress, 1);
      await finger.cancel();
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(details.states, isNot(contains(WidgetState.pressed)));
      expect(confirmed, 0);

      // The next one is let go of.
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });

    testWidgets('turned off with the knob at the end, it goes back', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(details.progress, 1);
      expect(details.label, isNot('Slide to pay'));
      await tester.pumpWidget(slide(enabled: false));
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(details.label, 'Slide to pay');
    });

    testWidgets('turned off once it is done, it stays at the end', (
      tester,
    ) async {
      await tester.pumpWidget(slide());
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(details.state, RawWorkState.done);
      await tester.pumpWidget(slide(enabled: false));
      await tester.pumpAndSettle();
      expect(details.progress, 1);
      expect(details.label, 'Paid');
    });

    for (final drags in [false, true]) {
      final how = drags ? 'drags it' : 'rests on it';
      testWidgets('it can be turned off while a finger $how', (tester) async {
        await tester.pumpWidget(slide());
        final finger = await tester.startGesture(knob(tester));
        if (drags) await finger.moveBy(const Offset(250, 0));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpWidget(slide(enabled: false));
        await tester.pumpAndSettle();
        await finger.up();
        await tester.pumpAndSettle();
        expect(details.progress, 0);
        expect(confirmed, 0);
      });

      testWidgets('it can go while a finger $how', (tester) async {
        await tester.pumpWidget(slide());
        final finger = await tester.startGesture(knob(tester));
        if (drags) await finger.moveBy(const Offset(250, 0));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpWidget(const SizedBox());
        await finger.up();
        expect(confirmed, 0);
      });
    }

    testWidgets('disabled: no focus, no drag', (tester) async {
      await tester.pumpWidget(slide(enabled: false));
      expect(details.states, {WidgetState.disabled});
      await tester.dragFrom(knob(tester), const Offset(250, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(details.states, {WidgetState.disabled});
    });
  });

  group('hold', () {
    final button = find.byType(RawHoldToConfirm);

    testWidgets('fills while it is held and confirms when it is full', (
      tester,
    ) async {
      await tester.pumpWidget(hold());
      final finger = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      expect(details.progress, closeTo(.5, .02));
      expect(confirmed, 0);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(confirmed, 1);
      expect(details.state, RawWorkState.done);
      await finger.up();
      await tester.pumpAndSettle();
      expect(details.progress, 1);
    });

    testWidgets('let go early it runs back and says to keep holding', (
      tester,
    ) async {
      await tester.pumpWidget(hold());
      for (final time in const [60, 700]) {
        final finger = await tester.startGesture(tester.getCenter(button));
        await tester.pump();
        await tester.pump(Duration(milliseconds: time));
        await finger.up();
        await tester.pump();
        expect(details.label, 'Keep holding', reason: '$time ms');
        await tester.pump(const Duration(milliseconds: 400));
        expect(details.progress, 0);
        await tester.pump(const Duration(seconds: 2));
        expect(details.label, 'Hold to delete');
      }
      expect(confirmed, 0);
    });

    testWidgets('under Reduce Motion it takes as long', (tester) async {
      await tester.pumpWidget(hold(still: true));
      final finger = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(confirmed, 0);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(confirmed, 1);
      await finger.up();
    });

    testWidgets('let go early under Reduce Motion, it is empty at once', (
      tester,
    ) async {
      await tester.pumpWidget(hold(still: true));
      final finger = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(details.progress, greaterThan(.3));
      await finger.up();
      await tester.pump();
      expect(details.progress, 0);
    });

    testWidgets('Space held fills it, let go runs back', (tester) async {
      await tester.pumpWidget(hold());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      expect(details.progress, greaterThan(.4));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(details.progress, 0);
      expect(confirmed, 0);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();
      expect(confirmed, 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('a finger that leaves it, or scrolls, lets it go', (
      tester,
    ) async {
      await tester.pumpWidget(hold());
      final finger = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await finger.moveBy(const Offset(0, 90));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(confirmed, 0);
      expect(details.progress, 0);
      await finger.up();

      await tester.pumpWidget(
        harness(
          SingleChildScrollView(
            child: Column(
              children: [
                RawHoldToConfirm(
                  label: 'Hold',
                  onConfirm: count,
                  builder: draw,
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      final scroll = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 20));
      await scroll.moveBy(const Offset(0, -30));
      await tester.pump(const Duration(seconds: 2));
      expect(confirmed, 0);
      await scroll.up();
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('a finger that the system takes away confirms nothing', (
      tester,
    ) async {
      await tester.pumpWidget(hold());
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(RawHoldToConfirm)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 600));
      expect(details.progress, greaterThan(.4));
      await finger.cancel();
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(details.progress, 0);
      expect(confirmed, 0);
    });

    testWidgets('it can be turned off, and go, while a finger holds it', (
      tester,
    ) async {
      for (final next in [hold(enabled: false), const SizedBox()]) {
        await tester.pumpWidget(hold());
        final finger = await tester.startGesture(
          tester.getCenter(find.byType(RawHoldToConfirm)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpWidget(next);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await finger.up();
        await tester.pumpAndSettle();
        expect(confirmed, 0);
      }
    });

    testWidgets('a mouse holds it, its second button does not', (tester) async {
      await tester.pumpWidget(hold());
      final right = await tester.startGesture(
        tester.getCenter(button),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(confirmed, 0);
      await right.up();
      final left = await tester.startGesture(
        tester.getCenter(button),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1150));
      await tester.pump();
      expect(confirmed, 1);
      await left.up();
    });
  });
}
