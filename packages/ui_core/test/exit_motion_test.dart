// Each ui_core overlay runs its look's exit motion before it unmounts: asked
// to close, its surface stays drawn while its animation runs down, and
// leaves the tree only once the motion has ended, never at once.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _surface = ValueKey('surface');

late Animation<double> _animation;
late VoidCallback _close;

// The surface, at its animation's opacity, as a look draws one.
Widget _drawn(Animation<double> animation, VoidCallback close) {
  _animation = animation;
  _close = close;
  return FadeTransition(
    opacity: animation.drive(Tween(begin: 0, end: 1)),
    child: const SizedBox(key: _surface, width: 120, height: 80),
  );
}

// A button that opens [open] from the page.
Widget _opener(void Function(BuildContext context) open) => harness(
  Builder(
    builder: (context) => Align(
      alignment: Alignment.topLeft,
      child: RawButton(
        semanticLabel: 'Open',
        onPressed: () => open(context),
        builder: (context, states, _) => plainFace('Open'),
      ),
    ),
  ),
);

// Closes the shown surface, then checks it is still drawn part way out, a
// frame at a time, and gone once the motion has run.
Future<void> _leavesWithItsMotion(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(find.byKey(_surface), findsOneWidget);
  expect(_animation.value, closeTo(1, 0.01));
  _close();
  var frames = 0;
  while (_animation.value > 0.9 && frames++ < 60) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(_animation.value, inExclusiveRange(0.01, 0.9));
  expect(find.byKey(_surface), findsOneWidget, reason: 'drawn as it leaves');
  await tester.pumpAndSettle();
  expect(find.byKey(_surface), findsNothing);
}

void main() {
  testWidgets('a popover or a menu (RawPopover)', (tester) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPopover(
            semanticLabel: 'Options',
            anchorBuilder: (context, anchor) => RawButton(
              onPressed: anchor.toggle,
              builder: (context, states, _) => plainFace('Open'),
            ),
            overlayBuilder: (context, info) =>
                _drawn(info.animation, info.close),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await _leavesWithItsMotion(tester);
  });

  testWidgets('a popover, a menu and a select leave on closeMotion, and on '
      'motion where none is given', (tester) async {
    const quick = RawMotion.spring(dampingRatio: 1, stiffness: 4000);
    const slow = RawMotion.spring(dampingRatio: 1, stiffness: 100);
    // The frames from the call to close until the surface is gone.
    Future<int> framesOut(Widget overlay, {int button = kPrimaryButton}) async {
      await tester.pumpWidget(harness(Center(child: overlay)));
      await tester.tap(find.text('Open'), buttons: button);
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsOneWidget);
      _close();
      var frames = 0;
      while (find.byKey(_surface).evaluate().isNotEmpty && frames < 300) {
        await tester.pump(const Duration(milliseconds: 16));
        frames++;
      }
      await tester.pumpWidget(const SizedBox());
      return frames;
    }

    Widget popover(RawMotion? closing) => RawPopover(
      motion: quick,
      closeMotion: closing,
      semanticLabel: 'Options',
      anchorBuilder: (context, anchor) => RawButton(
        onPressed: anchor.open,
        builder: (context, states, _) => plainFace('Open'),
      ),
      overlayBuilder: (context, info) => _drawn(info.animation, info.close),
    );
    Widget select(RawMotion? closing) => RawSelect<String>(
      value: 'Open',
      options: const ['Open'],
      onChanged: (_) {},
      semanticLabel: 'State',
      presentation: RawSelectPresentation.popover(
        motion: quick,
        closeMotion: closing,
        surfaceBuilder: (context, info, menu) =>
            _drawn(info.animation, info.close),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: field.toggle,
        builder: (context, states, _) => plainFace('Open'),
      ),
      optionBuilder: (context, option, states) => Text(option),
    );
    Widget region(RawMotion? closing) => RawContextMenu(
      motion: quick,
      closeMotion: closing,
      menuChildren: const [RawMenuEntry(label: 'Copy')],
      surfaceBuilder: (context, info, items) =>
          _drawn(info.animation, info.close),
      itemBuilder: (context, entry, level, states) => Text(entry.label),
      child: plainFace('Open'),
    );
    for (final (overlay, button) in [
      (popover, kPrimaryButton),
      (select, kPrimaryButton),
      (region, kSecondaryButton),
    ]) {
      final asItCame = await framesOut(overlay(null), button: button);
      final slower = await framesOut(overlay(slow), button: button);
      expect(asItCame, lessThan(15));
      expect(slower, greaterThan(asItCame * 3));
    }
  });

  testWidgets('a surface going on a closeMotion of its own lets a tap beside '
      'it through; the tap that closed it stays consumed', (tester) async {
    var behind = 0;
    await tester.pumpWidget(
      harness(
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => behind++,
              ),
            ),
            Center(
              child: RawPopover(
                closeMotion: const RawMotion.spring(
                  dampingRatio: 1,
                  stiffness: 100,
                ),
                consumeOutsideTaps: true,
                semanticLabel: 'Options',
                anchorBuilder: (context, anchor) => RawButton(
                  onPressed: anchor.toggle,
                  builder: (context, states, _) => plainFace('Open'),
                ),
                overlayBuilder: (context, info) =>
                    _drawn(info.animation, info.close),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 32));
    expect(behind, 0);
    expect(find.byKey(_surface), findsOneWidget, reason: 'on its way out');
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 32));
    expect(behind, 1);
    await tester.pumpAndSettle();
    expect(find.byKey(_surface), findsNothing);
  });

  testWidgets('a dialog', (tester) async {
    await tester.pumpWidget(
      _opener(
        (context) => Navigator.of(context).push(
          RawModalDialogRoute<void>(
            semanticLabel: 'Rename',
            builder: (context, d) => _drawn(d.animation, d.close),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await _leavesWithItsMotion(tester);
  });

  testWidgets('a bottom sheet', (tester) async {
    await tester.pumpWidget(
      _opener(
        (context) => Navigator.of(context).push(
          RawBottomSheetRoute<void>(
            builder: (context, d) => _drawn(d.animation, d.close),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await _leavesWithItsMotion(tester);
  });

  testWidgets('a side sheet', (tester) async {
    await tester.pumpWidget(
      _opener(
        (context) => Navigator.of(context).push(
          RawSideSheetRoute<void>(
            semanticLabel: 'Filters',
            builder: (context, sheet) => _drawn(sheet.animation, sheet.close),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await _leavesWithItsMotion(tester);
  });

  for (final ios in [false, true]) {
    testWidgets(
      'with less motion${ios ? ', as iOS sets it,' : ''} a popover and '
      'a toast are gone in the time of a short fade',
      (tester) async {
        if (ios) iosReduceMotion(tester);
        // The motion of a look whose parts take their time.
        const slow = RawMotion.spring(dampingRatio: .8, stiffness: 200);
        Future<void> isShort() async {
          await tester.pumpAndSettle();
          expect(find.byKey(_surface), findsOneWidget);
          _close();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          if (find.byKey(_surface).evaluate().isNotEmpty) {
            expect(_animation.value, lessThan(.05));
          }
          await tester.pump(const Duration(milliseconds: 60));
          await tester.pump();
          expect(find.byKey(_surface), findsNothing);
        }

        await tester.pumpWidget(
          harness(
            reduceMotion: !ios,
            Center(
              child: RawPopover(
                motion: slow,
                semanticLabel: 'Options',
                anchorBuilder: (context, anchor) => RawButton(
                  onPressed: anchor.toggle,
                  builder: (context, states, _) => plainFace('Open'),
                ),
                overlayBuilder: (context, info) =>
                    _drawn(info.animation, info.close),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await isShort();

        await tester.pumpWidget(
          harness(
            reduceMotion: !ios,
            RawToaster(
              motion: slow,
              toastBuilder: (context, toast) =>
                  _drawn(toast.animation, toast.dismiss),
              child: Builder(
                builder: (context) => RawButton(
                  onPressed: () => RawToaster.of(context)
                      .show(const RawToast(message: 'Saved', duration: null)),
                  builder: (context, states, _) => plainFace('Save'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Save'));
        await isShort();
      },
    );
  }
}
