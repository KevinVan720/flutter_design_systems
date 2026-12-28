// What opens and how, the wheels, and the edge that bends a picture.
import 'dart:typed_data';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/face/bend.dart';
import 'package:hyper_design_ui/src/parts/popover.dart' show HyperFloating;
import 'package:hyper_design_ui/src/parts/select.dart' show HyperMenuPanel;

import 'support.dart';

const _pane = Key('pane');

Widget _menu(void Function(String) chosen) => SizedBox(
  width: 370,
  height: 500,
  child: Align(
    alignment: Alignment.topRight,
    child: HyperMenu(
      semanticLabel: 'More',
      entries: [
        for (final name in const ['Copy', 'Move', 'Delete'])
          HyperMenuEntry(label: name, onPressed: () => chosen(name)),
      ],
      builder: (context, anchor) => HyperIconButton(
        icon: const HyperIcon(HyperIcons.more),
        semanticLabel: 'More',
        onPressed: anchor.toggle,
      ),
    ),
  ),
);

class _Toured extends StatefulWidget {
  const _Toured();

  @override
  State<_Toured> createState() => _TouredState();
}

class _TouredState extends State<_Toured> {
  final _target = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => HyperTour(
    steps: [HyperTourStep(target: _target, title: const Text('Search'))],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: HyperButton(
      key: _target,
      onPressed: () => setState(() => _step = 0),
      child: const Text('Show me'),
    ),
  );
}

void main() {
  for (final still in const [false, true]) {
    testWidgets(
      still
          ? "with less motion a tour's card only fades in"
          : "a tour's card grows out of its target, and goes back",
      (tester) async {
        await show(tester, const _Toured(), still: still);
        final words = find.text('Search');
        await tester.tap(find.text('Show me'));
        // The card is measured before it comes.
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        final early = tester.getRect(words);
        // The glass fades by itself: under a fade it would blur nothing.
        for (final fade in tester.widgetList<FadeTransition>(
          find.ancestor(
            of: find.byType(HyperFloating),
            matching: find.byType(FadeTransition),
          ),
        )) {
          expect(fade.opacity.value, 1);
        }
        await wait(tester);
        final there = tester.getRect(words);
        expect(early.width, still ? there.width : lessThan(there.width));
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(
          tester.getRect(words).width,
          still ? there.width : lessThan(there.width),
        );
        await wait(tester);
        expect(words, findsNothing);
        await clear(tester);
      },
    );
  }

  testWidgets('a button turns into its menu', (tester) async {
    String? chosen;
    await show(tester, _menu((name) => chosen = name));
    final button = tester.getRect(find.byType(HyperIconButton));
    await tester.tap(find.byType(HyperIconButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final early = tester.getRect(find.byType(HyperMenuPanel));
    expect(early.isEmpty, isFalse);
    await wait(tester);
    // Its upper and its end edge are the button's.
    final open = tester.getRect(find.byType(HyperMenuPanel));
    expect(open.top, closeTo(button.top, 1));
    expect(open.right, closeTo(button.right, 1));
    await tester.tap(find.text('Move'));
    await wait(tester);
    expect(chosen, 'Move');
    expect(find.text('Move'), findsNothing);
    await clear(tester);
  });

  testWidgets('a pressed row keeps to its card\'s round corners', (
    tester,
  ) async {
    await show(
      tester,
      HyperListGroup(
        children: [HyperListTile(title: const Text('Only row'), onTap: () {})],
      ),
    );
    final card = tester.getRect(find.byType(HyperListTile));
    final corner = card.topLeft + const Offset(1, 1);
    final rest = await seen(tester);
    final finger = await tester.startGesture(card.center);
    await wait(tester);
    final held = await seen(tester);
    expect(
      near(colorAt(tester, held, corner), colorAt(tester, rest, corner)),
      isTrue,
    );
    final inside = card.centerLeft + const Offset(6, 0);
    expect(
      near(colorAt(tester, held, inside), colorAt(tester, rest, inside)),
      isFalse,
    );
    await finger.cancel();
    await clear(tester);
  });

  testWidgets('a tap beside an open menu only closes it', (tester) async {
    var pressed = 0;
    await show(
      tester,
      Column(
        children: [
          _menu((_) {}),
          HyperButton(onPressed: () => pressed++, child: const Text('Under')),
        ],
      ),
    );
    await tester.tap(find.byType(HyperIconButton));
    await wait(tester);
    await tester.tap(find.text('Under'));
    await wait(tester);
    expect(find.byType(HyperMenuPanel), findsNothing);
    expect(pressed, 0);
    await tester.tap(find.text('Under'));
    expect(pressed, 1);
    await clear(tester);
  });

  testWidgets('with less motion a menu does not grow', (tester) async {
    await show(tester, _menu((_) {}), still: true);
    await tester.tap(find.byType(HyperIconButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    final early = tester.getRect(find.byType(HyperMenuPanel));
    await wait(tester);
    expect(tester.getRect(find.byType(HyperMenuPanel)), early);
    await clear(tester);
  });

  testWidgets('from right to left the menu has the other edge', (tester) async {
    await show(tester, _menu((_) {}), direction: TextDirection.rtl);
    final button = tester.getRect(find.byType(HyperIconButton));
    await tester.tap(find.byType(HyperIconButton));
    await wait(tester);
    final open = tester.getRect(find.byType(HyperMenuPanel));
    expect(open.top, closeTo(button.top, 1));
    expect(open.right, lessThanOrEqualTo(402 - 12 + 1));
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  testWidgets('with less motion a menu only fades in', (tester) async {
    await show(tester, _menu((_) {}), still: true);
    await tester.tap(find.byType(HyperIconButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final early = tester.getRect(find.text('Move'));
    await wait(tester);
    expect(tester.getRect(find.text('Move')), early);
    await clear(tester);
  });

  testWidgets('two buttons without room: the main one stands on top', (
    tester,
  ) async {
    await show(
      tester,
      width: 340,
      const HyperDialog(
        title: Text('Allow the calendar to be read?'),
        actions: [
          HyperButton(onPressed: _nothing, child: Text('Ask me again later')),
          HyperButton.primary(
            onPressed: _nothing,
            child: Text('Allow while in use'),
          ),
        ],
      ),
    );
    final main = tester.getRect(find.text('Allow while in use'));
    final other = tester.getRect(find.text('Ask me again later'));
    expect(main.bottom, lessThan(other.top));
    await clear(tester);
  });

  testWidgets('wheels have names over them and signs between them', (
    tester,
  ) async {
    await show(
      tester,
      width: 340,
      HyperWheelPicker(
        headings: const ['H', 'M'],
        separators: const [':'],
        columns: [
          for (final (name, count) in const [('Hours', 24), ('Minutes', 60)])
            HyperWheelColumn(
              semanticLabel: name,
              itemCount: count,
              looping: true,
              itemLabel: (i) => '$i'.padLeft(2, '0'),
            ),
        ],
        selection: const [23, 21],
        onChanged: (_) {},
      ),
    );
    final hours = tester.getCenter(find.text('23').first);
    final minutes = tester.getCenter(find.text('21').last);
    expect(tester.getCenter(find.text('H')).dx, closeTo(hours.dx, 1));
    expect(tester.getCenter(find.text('M')).dx, closeTo(minutes.dx, 1));
    expect(
      tester.getCenter(find.text(':')).dx,
      closeTo((hours.dx + minutes.dx) / 2, 1),
    );
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  test('a new accent is the switch\'s colour too', () {
    const mint = Color(0xFF00A37A);
    expect(HyperColors.dark.switchOn, isNot(HyperColors.dark.accent));
    expect(HyperColors.dark.copyWith(accent: mint).switchOn, isNull);
  });

  group('the edge of a clear piece', () {
    Widget page() => SizedBox(
      width: 320,
      height: 300,
      child: HyperScene(
        backdrop: const HyperBackdrop(
          shade: Color(0xFF2B5C98),
          picture: CustomPaint(painter: _Bands()),
        ),
        child: ListView(
          padding: const EdgeInsets.all(40),
          children: const [
            HyperCard(key: _pane, child: SizedBox(height: 120)),
            SizedBox(height: 400),
          ],
        ),
      ),
    );

    // How much the picture along the piece's upper edge and in its middle
    // changes with [feel].
    Future<ByteData> picture(WidgetTester tester, HyperFeel? feel) async {
      await tester.runAsync(HyperBend.load);
      await show(tester, page(), feel: feel);
      return seen(tester);
    }

    testWidgets('bends the picture behind it', (tester) async {
      final flat = await picture(
        tester,
        const HyperFeel(glass: HyperGlass(bend: 0)),
      );
      final bent = await picture(tester, null);
      expect(HyperBend.isReady.value, isTrue, reason: 'the program is there');
      final box = tester.getRect(find.byKey(_pane));
      final edge = Rect.fromLTRB(
        box.left + 24,
        box.top,
        box.right - 24,
        box.top + 6,
      );
      expect(changed(tester, flat, bent, edge), greaterThan(200));
      // In a corner the edge reaches a little further in.
      expect(changed(tester, flat, bent, box.deflate(12)), 0);
      expect(
        changed(
          tester,
          flat,
          bent,
          Rect.fromLTRB(box.left, box.top - 20, box.right, box.top - 1),
        ),
        0,
        reason: 'nothing leaves the piece',
      );
      await clear(tester);
    });

    testWidgets('comes in with its picture', (tester) async {
      await tester.runAsync(HyperBend.load);
      final backdrop = ValueNotifier<HyperBackdrop?>(null);
      addTearDown(backdrop.dispose);
      // How many points of the edge are far from a flat one's, a fifth of the
      // way in and at the end.
      Future<List<ByteData>> arriving(HyperFeel? feel) async {
        backdrop.value = null;
        await show(
          tester,
          SizedBox(
            width: 320,
            height: 300,
            child: ValueListenableBuilder(
              valueListenable: backdrop,
              builder: (context, now, card) =>
                  HyperScene(backdrop: now, child: card!),
              child: const Center(
                child: HyperCard(
                  key: _pane,
                  child: SizedBox(width: 240, height: 120),
                ),
              ),
            ),
          ),
          feel: feel,
        );
        backdrop.value = const HyperBackdrop(
          shade: Color(0xFF2B5C98),
          picture: CustomPaint(painter: _Bands()),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pump(const Duration(milliseconds: 30));
        final early = await seen(tester);
        await wait(tester);
        return [early, await seen(tester)];
      }

      final flat = await arriving(const HyperFeel(glass: HyperGlass(bend: 0)));
      final bent = await arriving(null);
      final box = tester.getRect(find.byKey(_pane));
      int far(int i) => changed(tester, flat[i], bent[i], box, least: 260);
      expect(far(1), greaterThan(100));
      expect(far(0), 0);
      await clear(tester);
    });

    testWidgets('is never ahead of its picture', (tester) async {
      await tester.runAsync(HyperBend.load);
      final backdrop = ValueNotifier<HyperBackdrop?>(null);
      addTearDown(backdrop.dispose);
      Future<List<ByteData>> arriving(double bend) async {
        backdrop.value = null;
        await show(
          tester,
          SizedBox(
            width: 320,
            height: 300,
            child: ValueListenableBuilder(
              valueListenable: backdrop,
              builder: (context, now, card) =>
                  HyperScene(backdrop: now, child: card!),
              child: const Center(
                child: HyperCard(
                  key: _pane,
                  child: SizedBox(width: 240, height: 120),
                ),
              ),
            ),
          ),
          feel: HyperFeel(glass: HyperGlass(bend: bend, rim: 0)),
        );
        // One colour: a bent edge of it looks like a flat one.
        backdrop.value = const HyperBackdrop(
          shade: Color(0xFF2B5C98),
          picture: ColoredBox(
            color: Color(0xFF2B5C98),
            child: SizedBox.expand(),
          ),
        );
        await tester.pump();
        final frames = <ByteData>[];
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          frames.add(await seen(tester));
        }
        return frames;
      }

      final flat = await arriving(0);
      final bent = await arriving(1);
      final box = tester.getRect(find.byKey(_pane)).deflate(1);
      for (var i = 0; i < flat.length; i++) {
        expect(changed(tester, flat[i], bent[i], box, least: 16), 0);
      }
      await clear(tester);
    });

    testWidgets('keeps up with a page that scrolls', (tester) async {
      await picture(tester, null);
      await tester.drag(find.byKey(_pane), const Offset(0, -30));
      await wait(tester);
      final moved = await seen(tester);
      // Everything painted anew looks the same.
      void again(RenderObject object) {
        object
          ..markNeedsPaint()
          ..visitChildren(again);
      }

      tester.binding.renderViews.first.visitChildren(again);
      await tester.pump();
      final fresh = await seen(tester);
      expect(
        changed(tester, moved, fresh, tester.getRect(find.byKey(_pane))),
        0,
      );
      await clear(tester);
    });

    testWidgets('is flat for who asks for more contrast', (tester) async {
      await tester.runAsync(HyperBend.load);
      await show(tester, page(), strong: true);
      final box = tester.getRect(find.byKey(_pane));
      final picture = await seen(tester);
      final edge = colorAt(tester, picture, box.topCenter + const Offset(9, 4));
      final middle = colorAt(tester, picture, box.center);
      expect(near(edge, middle), isTrue, reason: '$edge $middle');
      await clear(tester);
    });
  });
}

void _nothing() {}

/// Lines across, 4 high, in black and white.
class _Bands extends CustomPainter {
  const _Bands();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var y = 0.0; y < size.height; y += 8) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 4),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Bands old) => false;
}
