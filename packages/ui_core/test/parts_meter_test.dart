// A meter of several parts: the part a pointer, a key or a screen reader
// picks, on the bar and on the names.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _parts = [
  RawMeterPart('Photos', 50),
  RawMeterPart('Videos', 25, color: Color(0xFFAA3300)),
  RawMeterPart('Empty', 0),
];

void main() {
  late RawPartsMeterDetails details;
  int? heard;

  Widget meter({
    List<RawMeterPart> parts = _parts,
    double? total = 100,
    String? freeLabel = 'Free',
    TextDirection direction = TextDirection.ltr,
    bool still = false,
  }) => harness(
    textDirection: direction,
    reduceMotion: still,
    Center(
      child: SizedBox(
        width: 200,
        child: RawPartsMeter(
          parts: parts,
          total: total,
          freeLabel: freeLabel,
          semanticLabel: 'Storage',
          formatValue: (value) => '${value.round()} GB',
          onActivePartChanged: (i) => heard = i,
          builder: (context, d) {
            details = d;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RawPartsMeterBar(
                  child: SizedBox(key: Key('bar'), height: 10, width: 200),
                ),
                const SizedBox(height: 40),
                for (final (i, part) in [...d.parts, ?d.free].indexed)
                  RawPartsMeterItem(
                    index: i,
                    child: SizedBox(height: 30, child: Text(part.label)),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );

  Offset bar(WidgetTester tester, double at) {
    final box = tester.getRect(find.byKey(const Key('bar')));
    return Offset(box.left + box.width * at, box.center.dy);
  }

  setUp(() => heard = null);

  testWidgets('the parts, one after the other, and what is free', (
    tester,
  ) async {
    await tester.pumpWidget(meter());
    expect([for (final part in details.parts) part.share], [.5, .25, 0]);
    expect([for (final part in details.parts) part.start], [0, .5, .75]);
    expect(details.parts[1].valueText, '25 GB');
    expect(details.parts[1].color, const Color(0xFFAA3300));
    expect(details.free!.share, closeTo(.25, .0001));
    expect(details.free!.valueText, '25 GB');
    // Without a whole, the parts are all of it.
    await tester.pumpWidget(meter(total: null, freeLabel: null, still: true));
    await tester.pumpAndSettle();
    expect(details.parts.first.share, closeTo(2 / 3, .0001));
    expect(details.free, isNull);
  });

  testWidgets('a mouse picks the part and the name under it', (tester) async {
    await tester.pumpWidget(meter());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(bar(tester, .6));
    await tester.pump();
    expect(details.activePart!.label, 'Videos');
    expect(heard, 1);
    // A little over a thin bar still counts.
    await mouse.moveTo(bar(tester, .9) + const Offset(0, 12));
    await tester.pump();
    expect(details.activePart!.label, 'Free');
    expect(heard, 3);
    await mouse.moveTo(tester.getCenter(find.text('Photos')));
    await tester.pump();
    expect(heard, 0);
    // Nothing between them, and nothing in an empty one.
    await mouse.moveTo(bar(tester, .5) + const Offset(0, 25));
    await tester.pump();
    expect(details.active, isNull);
    await mouse.moveTo(tester.getCenter(find.text('Empty')));
    await tester.pump();
    expect(heard, isNull);
  });

  testWidgets('a tap holds a part until a tap elsewhere; a finger moves '
      'along', (tester) async {
    await tester.pumpWidget(meter());
    await tester.tapAt(bar(tester, .1));
    await tester.pump(const Duration(seconds: 1));
    expect(heard, 0);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    expect(heard, isNull);
    final finger = await tester.startGesture(bar(tester, .1));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveTo(bar(tester, .7));
    await tester.pump();
    expect(heard, 1);
    await finger.up();
    await tester.pump();
    expect(heard, isNull);
  });

  testWidgets('keys, in the reading direction, past an empty part', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      final on = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(meter(direction: direction));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (final to in [1, 3, 3]) {
        await tester.sendKeyEvent(on);
        await tester.pump();
        expect(details.active, to, reason: '$direction');
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(heard, 0);
    }
  });

  testWidgets('coming by keyboard picks the first part, leaving lets go', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(meter());
    expect(details.active, isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect((details.active, heard), (0, 0));
    String said() =>
        tester.getSemantics(find.bySemanticsLabel('Storage')).value;
    expect(said(), contains('Free'), reason: 'all of it at first');
    // A mouse passes: the keys' part is back once it has gone.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect((details.active, heard), (1, 1));
    expect(said(), '25%, Videos: 25 GB');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(bar(tester, .9));
    await tester.pump();
    expect((details.active, heard), (3, 3));
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect((details.active, heard), (1, 1));
    // Escape is left to what holds the meter.
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isFalse);
    expect(heard, 1);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect((details.active, heard), (null, null));
    handle.dispose();
  });

  testWidgets('a part that goes while it is picked is let go after the app '
      'has built', (tester) async {
    final parts = ValueNotifier(_parts);
    addTearDown(parts.dispose);
    int? shown;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) => ValueListenableBuilder(
            valueListenable: parts,
            builder: (context, parts, _) => RawPartsMeter(
              parts: parts,
              semanticLabel: 'Storage',
              onActivePartChanged: (i) => setState(() => shown = i),
              builder: (context, d) {
                details = d;
                return const RawPartsMeterBar(child: SizedBox(height: 10));
              },
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(shown, 1);
    parts.value = const [RawMeterPart('Photos', 50)];
    await tester.pump();
    await tester.pump();
    expect((details.active, shown), (0, 0));
  });

  testWidgets('right to left the first part is at the right', (tester) async {
    await tester.pumpWidget(meter(direction: TextDirection.rtl));
    await tester.tapAt(bar(tester, .9));
    await tester.pump();
    expect(heard, 0);
  });

  testWidgets('a screen reader hears all of it, or steps through', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(meter());
    final node = tester.getSemantics(find.bySemanticsLabel('Storage'));
    expect(
      node.value,
      '50%, Photos: 50 GB, 25%, Videos: 25 GB, 25%, Free: 25 GB',
    );
    semanticsOwner().performAction(node.id, SemanticsAction.increase);
    await tester.pump();
    expect(heard, 0);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Storage')).value,
      '50%, Photos: 50 GB',
    );
    handle.dispose();
  });

  testWidgets('new values move there from what is drawn', (tester) async {
    await tester.pumpWidget(meter());
    await tester.pumpWidget(meter(parts: const [RawMeterPart('Photos', 90)]));
    await tester.pump(const Duration(milliseconds: 60));
    expect(details.parts.single.share, inExclusiveRange(.5, .9));
    expect(details.parts.single.valueText, '90 GB');
    await tester.pumpAndSettle();
    expect(details.parts.single.share, closeTo(.9, .0001));
  });
}
