import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;

import 'scene.dart';

// A button without glass: Apple's borderless one.
void main() {
  double left(WidgetTester t) => t
      .widget<Strength>(
        find.descendant(
          of: find.byType(GlassButton),
          matching: find.byType(Strength),
        ),
      )
      .strength;
  Color ink(WidgetTester t) =>
      DefaultTextStyle.of(t.element(find.text('Show all'))).style.color!;

  Future<void> show(
    WidgetTester t, {
    VoidCallback? onPressed,
    Brightness brightness = Brightness.light,
    Color? color,
    bool still = false,
  }) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: Center(
              child: GlassButton.plain(
                onPressed: onPressed,
                brightness: brightness,
                color: color,
                child: const Text('Show all'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'it is in the accent or its own colour with no glass under it, grey when it is off',
    (t) async {
      await show(t, onPressed: () {});
      expect(find.byType(Glass), findsNothing);
      expect(ink(t), GlassScope.accentOf(t.element(find.text('Show all'))));
      await show(t, onPressed: () {}, color: const Color(0xFF34C759));
      expect(ink(t), const Color(0xFF34C759));
      await show(t, color: const Color(0xFF34C759));
      expect(ink(t), const Color(0x4D3C3C43));
      await show(t, brightness: Brightness.dark);
      expect(ink(t), const Color(0x4DEBEBF5));
    },
  );

  for (final (brightness, held) in const [
    (Brightness.light, .3),
    (Brightness.dark, .39),
  ]) {
    testWidgets(
      'held it is pale from the first frame on, let go it comes back in about .3 s, ${brightness.name}',
      (t) async {
        await show(t, onPressed: () {}, brightness: brightness);
        expect(left(t), 1);
        final finger = await t.startGesture(
          t.getCenter(find.byType(GlassButton)),
        );
        await t.pump(const Duration(milliseconds: 100));
        await t.pump();
        expect(left(t), closeTo(held, .001));
        await t.pump(const Duration(seconds: 1));
        expect(left(t), closeTo(held, .001));
        await finger.up();
        await t.pump();
        // How much of the way it has come after so many ms.
        var at = 0;
        for (final (ms, share) in const [
          (40, .15),
          (80, .32),
          (120, .5),
          (160, .67),
          (260, .9),
        ]) {
          await t.pump(Duration(milliseconds: ms - at));
          at = ms;
          expect(
            (left(t) - held) / (1 - held),
            closeTo(share, .05),
            reason: 'after $ms ms',
          );
        }
        await t.pumpAndSettle();
        expect(left(t), 1);
      },
    );
  }

  testWidgets(
    'it takes the room of its words, at least what a finger needs, and with less motion comes back at once',
    (t) async {
      var taps = 0;
      await show(t, onPressed: () => taps++, still: true);
      final words = t.getRect(find.text('Show all')),
          box = t.getRect(find.byType(GlassButton));
      expect(box.width, words.width);
      // As far as a finger reaches here (scene.dart's 40), 28 in a GlassHost.
      expect(box.height, 40);
      await t.tapAt(box.topLeft + const Offset(1, 1));
      expect(taps, 1);
      // With motion a good part of it would still be missing.
      await t.pump(const Duration(milliseconds: 120));
      await t.pump(const Duration(milliseconds: 16));
      expect(left(t), 1);
    },
  );

  testWidgets('a sign alone is named for a screen reader', (t) async {
    await ready(t);
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      stage(
        Center(
          child: GlassButton.plain(
            onPressed: () {},
            semanticLabel: 'More',
            icon: const Icon(IconData(0x2022)),
          ),
        ),
      ),
    );
    expect(
      t.getSemantics(find.bySemanticsLabel('More')),
      isSemantics(label: 'More', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
