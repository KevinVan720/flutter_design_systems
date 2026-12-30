import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

// What lies on a grouped sheet, as on Apple's with a Form (an iPhone 16e simulator,
// iOS 27.2). Short of the full height its cards are a tint over the glass and a menu's value is in the label's colour; at the full height
// they are opaque and the value is the accent's. A finger that sets off on a list scrolled away takes the list to its top and past it, the
// sheet staying, and the list gives as Apple's does there.
void main() {
  const frame = Duration(microseconds: 16667);
  final pane = find.byType(GlassPane);
  final card = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Card');
  final chevrons = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_ChevronsPainter',
  );

  Widget sheet({
    bool grouped = true,
    bool dark = false,
    ScrollController? scroll,
    int rows = 1,
    Widget? more,
  }) => MediaQuery(
    data: MediaQueryData(
      size: const Size(390, 844),
      platformBrightness: dark ? Brightness.dark : Brightness.light,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      // The app's scrolling, as GlassApp gives it.
      child: ScrollConfiguration(
        behavior: const GlassScrollBehavior(),
        child: GlassScope(
          child: Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) {},
              heights: const [.532, 1],
              grouped: grouped,
              content: (context) => ListView(
                controller: scroll,
                children: [
                  GlassListSection(
                    children: [
                      GlassListRow(
                        title: const Text('Sort by'),
                        trailing: GlassMenuPicker<String>(
                          value: 'Due date',
                          options: const ['Due date', 'Title'],
                          onChanged: (_) {},
                        ),
                      ),
                      ?more,
                    ],
                  ),
                  for (var i = 0; i < rows; i++)
                    GlassListSection(
                      children: [
                        for (var j = 0; j < 4; j++)
                          GlassListRow(title: Text('Row $i.$j')),
                      ],
                    ),
                ],
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, Widget w) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(w);
    await t.pumpAndSettle();
  }

  Future<void> grab(WidgetTester t) =>
      t.tap(find.bySemanticsLabel('Drag handle'));
  Color fill(WidgetTester t) =>
      (t.widget(card.first) as dynamic).color as Color;
  Color words(WidgetTester t) =>
      t.renderObject<RenderParagraph>(find.text('Due date')).text.style!.color!;
  Color marks(WidgetTester t) =>
      (t.widget<CustomPaint>(chevrons).painter as dynamic).color as Color;

  testWidgets(
    'short of the full height a card is a tint over the glass and the value is in the label colour, the chevrons in the accent',
    (t) async {
      for (final (dark, tint, ink, chevron, solid, accent) in [
        (false, 0x12000000, 0xFF000000, 0xFF007BEC, 0xFFFFFFFF, 0xFF0088FF),
        (true, 0x13FFFFFF, 0xFFFFFFFF, 0xFF23B2FC, 0xFF2C2C2E, 0xFF0091FF),
      ]) {
        await t.pumpWidget(const SizedBox());
        await show(t, sheet(dark: dark));
        expect(fill(t).toARGB32(), tint, reason: 'medium');
        expect(words(t).toARGB32(), ink);
        expect(marks(t).toARGB32(), chevron);
        // Up: all of it at once, from the first frame it moves.
        await grab(t);
        await t.pump();
        await t.pump(frame);
        expect(fill(t).toARGB32(), solid, reason: 'on its way up');
        expect(words(t).toARGB32(), accent);
        expect(marks(t).toARGB32(), accent);
        await t.pumpAndSettle();
        expect(fill(t).toARGB32(), solid, reason: 'large');
        // Down: the value at once, the card fading with the grouped colour over 340 ms, never darker than either end on the way.
        await grab(t);
        await t.pump();
        await t.pump(frame);
        expect(words(t).toARGB32(), ink, reason: 'on its way down');
        final seen = <double>[];
        for (var i = 0; i < 24; i++) {
          await t.pump(frame);
          seen.add(fill(t).a);
        }
        expect(seen.first, inExclusiveRange(Color(tint).a, 1));
        for (var i = 1; i < seen.length; i++) {
          expect(seen[i], lessThanOrEqualTo(seen[i - 1] + 1e-9));
        }
        await t.pumpAndSettle();
        expect(fill(t).toARGB32(), tint);
      }
    },
  );

  testWidgets(
    'short of the full height the lines between rows tint the card as it does, and turn opaque with it',
    (t) async {
      RenderObject row(String title) => t.renderObject(
        find
            .descendant(
              of: find
                  .ancestor(
                    of: find.text(title),
                    matching: find.byType(GlassListRow),
                  )
                  .first,
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      PaintPattern line(int color) => paints
        ..something(
          (method, args) =>
              method == #drawRect &&
              (args[1] as Paint).color.toARGB32() == color,
        );
      for (final (dark, tint, solid) in [
        (false, 0x19000000, 0x1E3C3C3C),
        (true, 0x3ABBBBBB, 0x80545458),
      ]) {
        await t.pumpWidget(const SizedBox());
        await show(t, sheet(dark: dark));
        expect(row('Row 0.0'), line(tint), reason: 'medium');
        await grab(t);
        await t.pumpAndSettle();
        expect(row('Row 0.0'), line(solid), reason: 'large');
      }
    },
  );

  testWidgets('short of the full height a value and the chevron are a step from the glass, at the full height the greys; a subtitle and a count are half '
      'the ink at both', (t) async {
    for (final (dark, value, chevron, grey, third, half, blend) in [
      (
        false,
        102,
        76,
        0x993C3C43,
        0x4D3C3C43,
        0x80000000,
        BlendMode.difference,
      ),
      (true, 77, 51, 0x99EBEBF5, 0x4DEBEBF5, 0x80FFFFFF, BlendMode.plus),
    ]) {
      await t.pumpWidget(const SizedBox());
      await show(
        t,
        sheet(
          dark: dark,
          more: GlassListRow(
            title: const Text('Route'),
            subtitle: const Text('Along the shore'),
            additionalInfo: const Text('Coast'),
            badge: const Text('12'),
            accessory: GlassRowAccessory.chevron,
            onTap: () {},
          ),
        ),
      );
      TextStyle style(String words) =>
          t.renderObject<RenderParagraph>(find.text(words)).text.style!;
      final row = find.ancestor(
        of: find.text('Route'),
        matching: find.byType(GlassListRow),
      );
      PaintPattern arrow(int color, BlendMode mode) =>
          paints..something((method, args) {
            if (method != #drawPath) return false;
            final paint = args[1] as Paint;
            return paint.style == PaintingStyle.stroke &&
                paint.color.toARGB32() == color &&
                paint.blendMode == mode;
          });
      final step = style('Coast').foreground!;
      expect((step.color.r * 255).round(), value);
      expect(step.blendMode, blend);
      void still() {
        expect(style('Along the shore').color!.toARGB32(), half);
        expect(style('12').color!.toARGB32(), half);
      }

      still();
      expect(row, arrow(0xFF000000 | chevron * 0x010101, blend));
      await grab(t);
      await t.pump();
      await t.pump(frame);
      expect(style('Coast').color!.toARGB32(), grey, reason: 'on its way up');
      await t.pumpAndSettle();
      expect(style('Coast').color!.toARGB32(), grey);
      still();
      expect(row, arrow(third, BlendMode.srcOver));
    }
  });

  testWidgets(
    'on a sheet without the grouped colour a card stays opaque and the value the accent\'s',
    (t) async {
      await show(t, sheet(grouped: false));
      expect(fill(t).toARGB32(), 0xFFFFFFFF);
      expect(words(t).toARGB32(), 0xFF0088FF);
    },
  );

  testWidgets(
    'a finger that sets off on a list scrolled away takes it to its top and past it, the sheet staying, giving as Apple\'s',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(t, sheet(scroll: scroll, rows: 12));
      await grab(t);
      await t.pumpAndSettle();
      final top = t.getRect(pane).top;
      scroll.jumpTo(220);
      await t.pump();
      final g = await t.startGesture(const Offset(195, 300));
      // Past the slop, then the rest of the way to the top one to one.
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(0, 4));
        await t.pump(frame);
      }
      final left = scroll.position.pixels;
      expect(left, lessThan(220));
      for (var moved = 0.0; moved < left + 100 - 1e-9; moved += 2) {
        await g.moveBy(const Offset(0, 2));
        await t.pump(frame);
      }
      // 100 points of finger past the top: .437 d (1 - e^(-100 / .753 d)), d the list's length on screen.
      final d = scroll.position.viewportDimension;
      expect(
        -scroll.position.pixels,
        moreOrLessEquals(
          .437 * d * (1 - math.exp(-100 / (.753 * d))),
          epsilon: 1,
        ),
      );
      expect(t.getRect(pane).top, top, reason: 'the sheet stays');
      await g.up();
      await t.pumpAndSettle();
      expect(scroll.position.pixels, 0);
      expect(t.getRect(pane).top, top);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'short of the full height a finger up on the list takes the sheet up, the list still',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(t, sheet(scroll: scroll, rows: 12));
      final from = t.getRect(pane).top;
      final g = await t.startGesture(Offset(195, from + 250));
      for (var i = 0; i < 30; i++) {
        await g.moveBy(const Offset(0, -5));
        await t.pump(frame);
      }
      expect(t.getRect(pane).top, lessThan(from - 100));
      expect(scroll.position.pixels, 0);
      await g.up();
      await t.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
