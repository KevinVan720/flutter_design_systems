// RawMotion.timed(exact: true): what opens and closes keeps to the time and the
// curve it is given, there and back, until something turns it on its way.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _exact = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  reverseDuration: Duration(milliseconds: 100),
  curve: Curves.easeOut,
  reverseCurve: Curves.easeIn,
  exact: true,
);
const _asSpring = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  reverseDuration: Duration(milliseconds: 100),
  curve: Curves.easeOut,
  reverseCurve: Curves.easeIn,
);

typedef _Part = ({
  Widget Function(RawMotion motion) build,
  void Function() open,
  void Function() close,
  Animation<double> Function() way,
});

_Part _popover() {
  late RawOverlayAnchor key;
  late Animation<double> way;
  return (
    build: (motion) => RawPopover(
      motion: motion,
      anchorBuilder: (context, anchor) {
        key = anchor;
        return const SizedBox.square(dimension: 40);
      },
      overlayBuilder: (context, info) {
        way = info.animation;
        return const SizedBox.square(dimension: 40);
      },
    ),
    open: () => key.open(),
    close: () => key.close(),
    way: () => way,
  );
}

_Part _dialog() {
  late BuildContext page;
  late RawMotion motion;
  late Animation<double> way;
  return (
    build: (given) => Builder(
      builder: (context) {
        page = context;
        motion = given;
        return const SizedBox();
      },
    ),
    open: () => Navigator.of(page)
        .push(
          RawModalDialogRoute<void>(
            motion: motion,
            semanticLabel: 'A dialog',
            builder: (context, details) {
              way = details.animation;
              return const SizedBox.square(dimension: 40);
            },
          ),
        )
        .ignore(),
    close: () => Navigator.of(page).pop(),
    way: () => way,
  );
}

_Part _toast() {
  late BuildContext page;
  late Animation<double> way;
  RawToastController? shown;
  return (
    build: (motion) => RawToaster(
      motion: motion,
      toastBuilder: (context, details) {
        way = details.animation;
        return const SizedBox.square(dimension: 40);
      },
      child: Builder(
        builder: (context) {
          page = context;
          return const SizedBox();
        },
      ),
    ),
    open: () =>
        shown = RawToaster.of(page).show(const RawToast(message: 'Saved')),
    close: () => shown!.dismiss(),
    way: () => way,
  );
}

void main() {
  const step = Duration(milliseconds: 20);

  for (final (name, make) in [
    ('a popover', _popover),
    ('a dialog', _dialog),
    ('a toast', _toast),
  ]) {
    testWidgets('$name runs on its curve, there and back', (tester) async {
      final part = make();
      await tester.pumpWidget(harness(Center(child: part.build(_exact))));
      part.open();
      await tester.pump();
      await tester.pump();
      for (var ms = 0; ms <= 200; ms += 20) {
        expect(
          part.way().value,
          moreOrLessEquals(Curves.easeOut.transform(ms / 200), epsilon: 0.001),
          reason: '$ms ms in',
        );
        await tester.pump(step);
      }
      part.close();
      await tester.pump();
      for (var ms = 0; ms < 100; ms += 20) {
        expect(
          part.way().value,
          moreOrLessEquals(
            Curves.easeIn.transform(1 - ms / 100),
            epsilon: 0.001,
          ),
          reason: '$ms ms out',
        );
        await tester.pump(step);
      }
      await tester.pumpAndSettle();
      expect(part.way().value, 0);
    });

    testWidgets('$name closed on its way goes on from there', (tester) async {
      final part = make();
      await tester.pumpWidget(harness(Center(child: part.build(_exact))));
      part.open();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final before = part.way().value;
      expect(before, inExclusiveRange(0.3, 0.7));
      part.close();
      await tester.pump();
      expect(part.way().value, moreOrLessEquals(before, epsilon: 0.001));
      // It still has the speed of its way in: a little further, then back.
      await tester.pump(const Duration(milliseconds: 4));
      expect(part.way().value, greaterThan(before));
      await tester.pumpAndSettle();
      expect(part.way().value, 0);
    });

    testWidgets('$name runs on the spring without it', (tester) async {
      final part = make();
      await tester.pumpWidget(harness(Center(child: part.build(_asSpring))));
      part.open();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(
        part.way().value,
        greaterThan(Curves.easeOut.transform(0.3) + 0.2),
      );
      part.close();
      await tester.pumpAndSettle();
    });
  }

  test('under Reduce Motion a fade keeps the curve and ends within 150 ms', () {
    final fade = const RawMotionPolicy(mode: RawMotionMode.reduced)
        .simulationOf(_exact, from: 0, to: 1, effects: true);
    for (var ms = 0; ms <= 150; ms += 25) {
      expect(
        fade.x(ms / 1000),
        moreOrLessEquals(Curves.easeOut.transform(ms / 150), epsilon: 0.001),
        reason: '$ms ms in',
      );
    }
    expect(fade.isDone(0.149), isFalse);
    expect(fade.isDone(0.15), isTrue);
  });

  test('with motion off it lands at once', () {
    final landing = const RawMotionPolicy(mode: RawMotionMode.off)
        .simulationOf(_exact, from: 0, to: 1);
    expect(landing.x(0), 1);
  });

  test('two tokens that differ in it alone are not equal', () {
    expect(_exact, isNot(_asSpring));
    expect(RawMotion.lerp(_asSpring, _exact, 1), _exact);
    expect(RawMotion.lerp(_asSpring, _exact, 0.4), isNot(_exact));
  });
}
