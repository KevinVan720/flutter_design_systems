import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

// What lies on a sheet along the foot of a phone is laid out as wide as the screen and drawn as large as its glass is wide: .962 where that
// stands 8 points in from the sides of an iPhone Air, and it grows with the sheet, as Apple's does.
void main() {
  late List<double>? heights;
  late int pressed;
  setUp(() {
    heights = const [.5, 1];
    pressed = 0;
  });
  const button = Key('button'),
      foot = Key('foot'),
      menu = Key('menu'),
      held = Key('held');
  const frame = Duration(microseconds: 16667);
  final pane = find.byType(GlassPane).first;

  Widget page(Size size) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: const EdgeInsets.only(top: 68, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 68, bottom: 34),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: GlassSheet(
            open: true,
            heights: heights,
            onOpenChanged: (_) {},
            content: (context) => SizedBox(
              height: 400,
              child: Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      for (var i = 0; i < 40; i++)
                        SizedBox(height: 50, child: Text('Row $i')),
                    ],
                  ),
                  Positioned(
                    right: 20,
                    top: 100,
                    child: GestureDetector(
                      onTap: () => pressed++,
                      child: const ColoredBox(
                        key: button,
                        color: Color(0xFF0088FF),
                        child: SizedBox(width: 100, height: 44),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    top: 160,
                    child: GlassMenu(
                      items: [GlassMenuItem(label: 'One', onPressed: () {})],
                      child: const SizedBox(key: menu, width: 100, height: 44),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    top: 220,
                    child: GlassContextMenu(
                      items: [GlassMenuItem(label: 'Two', onPressed: () {})],
                      child: const SizedBox(key: held, width: 100, height: 44),
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SizedBox(key: foot, height: 10),
                  ),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, [Size size = const Size(420, 912)]) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(page(size));
    await t.pumpAndSettle();
  }

  testWidgets(
    'at its lower height all on it is as much smaller as the sheet is narrower than the screen, and grows with it to its own size',
    (t) async {
      await show(t);
      void fits(String when) {
        final sheet = t.getRect(pane),
            k = sheet.width / 420,
            box = t.getRect(find.byKey(button));
        expect(t.getSize(find.byKey(button)), const Size(100, 44));
        expect(box.width, closeTo(100 * k, .01), reason: when);
        expect(box.height, closeTo(44 * k, .01), reason: when);
        expect(sheet.right - box.right, closeTo(20 * k, .01), reason: when);
        expect(box.top - sheet.top, closeTo(100 * k, .01), reason: when);
        // Under a list as long as the sheet is high.
        expect(
          t.getRect(find.byKey(foot)).bottom,
          closeTo(sheet.bottom, .01),
          reason: when,
        );
      }

      expect(t.getRect(pane).width, 404);
      fits('half');
      await t.tap(find.bySemanticsLabel('Drag handle'));
      for (var i = 0; i < 20; i++) {
        await t.pump(frame);
        fits('frame $i');
      }
      await t.pumpAndSettle();
      expect(t.getRect(find.byKey(button)).size, const Size(100, 44));
      fits('full');
    },
  );

  testWidgets('it answers where it is drawn', (t) async {
    await show(t);
    final box = t.getRect(find.byKey(button));
    await t.tapAt(box.topLeft + const Offset(1, 1));
    await t.tapAt(box.bottomRight - const Offset(1, 1));
    expect(pressed, 2);
    await t.tapAt(box.topLeft - const Offset(1, 1));
    await t.pumpAndSettle();
    expect(pressed, 2);
  });

  testWidgets(
    'a finger on a list on it takes the sheet as far as the finger goes',
    (t) async {
      // How far a finger that comes down [at] below the sheet's top takes it up with 100 points, once it has it.
      Future<double> taken(double at) async {
        await show(t);
        final top = t.getRect(pane).top,
            g = await t.startGesture(Offset(100, top + at));
        for (final by in [30.0, 10.0]) {
          await g.moveBy(Offset(0, -by));
          await t.pump(frame);
        }
        final from = t.getRect(pane).top;
        for (var i = 0; i < 10; i++) {
          await g.moveBy(const Offset(0, -10));
          await t.pump(frame);
        }
        final way = from - t.getRect(pane).top;
        await g.up();
        await t.pumpWidget(const SizedBox());
        return way;
      }

      final beside = await taken(12);
      // Where it is laid out. What the glass does under the finger comes on top, some 4 points here: on an iPhone's simulator 105 in all.
      expect(beside, inInclusiveRange(99, 102));
      expect(await taken(250), closeTo(beside, .01));
    },
  );

  testWidgets(
    'a menu opens out of its button, and what is held lifts, from where it is drawn and as large as that',
    (t) async {
      await show(t);
      for (final (what, name) in [(menu, 'One'), (held, 'Two')]) {
        final rest = t.getRect(find.byKey(what));
        expect(rest.width, closeTo(100 * 404 / 420, .01));
        final finger = await t.startGesture(rest.center);
        if (what == held) {
          // Under the finger it grows from there.
          await t.pump(const Duration(milliseconds: 150));
          await t.pump(const Duration(milliseconds: 50));
          final grown = t.getRect(find.byKey(what));
          expect(grown.width / rest.width, inInclusiveRange(1, 1.06));
          // The sheet under it gives a little too.
          expect((grown.center - rest.center).distance, lessThan(1));
          await t.pump(const Duration(seconds: 1));
        }
        await finger.up();
        // It is on the overlay from the next frame.
        await t.pump();
        await t.pump();
        // A menu's button is on the page too, out of sight.
        final away = find.byKey(what).last, set = t.getRect(away);
        expect(find.byKey(what), findsNWidgets(what == menu ? 2 : 1));
        expect(t.getSize(away), const Size(100, 44));
        expect(set.width / rest.width, inInclusiveRange(.98, 1.2));
        expect((set.center - rest.center).distance, lessThan(4));
        await t.pumpAndSettle();
        expect(find.text(name), findsOneWidget);
        await t.tapAt(const Offset(20, 100));
        await t.pumpAndSettle();
        expect(find.text(name), findsNothing);
        expect(t.getRect(find.byKey(what)), rectMoreOrLessEquals(rest));
      }
    },
  );

  testWidgets('one as high as what lies on it is that much lower too', (
    t,
  ) async {
    heights = null;
    await show(t);
    expect(t.getRect(pane).height, closeTo(400 * 404 / 420, .01));
    expect(t.getRect(find.byKey(button)).width, closeTo(100 * 404 / 420, .01));
  });

  testWidgets('on a wide screen a card is drawn in its own size', (t) async {
    await show(t, const Size(834, 1210));
    expect(t.getRect(find.byKey(button)).size, const Size(100, 44));
  });
}
