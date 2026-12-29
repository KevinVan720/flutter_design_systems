import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope, RawTreeController;

import 'scene.dart';

// Where the keyboard's ring lies with a Mac's sizes on a part with neighbours: whole, and on none of them.
void main() {
  SceneBinding.instance;
  const window = Size(700, 460);

  Future<void> show(WidgetTester t, Widget child) async {
    await ready(t, size: window);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: stage(
          Overlay.wrap(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.all(40), child: child),
            ),
          ),
          color: const Color(0xFFFFFFFF),
          size: window,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Goes on with Tab, or with [then] from there, until the keyboard is on [what].
  Future<void> go(
    WidgetTester t,
    Finder what, {
    LogicalKeyboardKey? then,
  }) async {
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    for (var i = 0; i < 6 && !Focus.of(t.element(what)).hasFocus; i++) {
      await t.sendKeyEvent(then ?? LogicalKeyboardKey.tab);
      await t.pump();
    }
    expect(Focus.of(t.element(what)).hasFocus, isTrue);
    await t.pump(const Duration(milliseconds: 400));
  }

  // What has changed once it is there.
  Future<Rect> ringed(
    WidgetTester t,
    Finder what, {
    LogicalKeyboardKey? then,
  }) async {
    final rest = await see(t);
    await go(t, what, then: then);
    return (await see(t)).changed(rest);
  }

  void lies(Rect ring, Rect part) {
    expect(ring.left, closeTo(part.left, 1));
    expect(ring.top, closeTo(part.top, 1));
    expect(ring.right, closeTo(part.right, 1));
    expect(ring.bottom, closeTo(part.bottom, 1));
  }

  testWidgets('within a row, whose neighbours have a ground of their own', (
    t,
  ) async {
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassAnimatedRows<String>(
          items: const ['Passport', 'Charger', 'Book'],
          background: const Color(0xFFFFFFFF),
          itemBuilder: (context, item) =>
              GlassListRow(title: Text(item), onTap: () {}),
        ),
      ),
    );
    final row = t.getRect(find.widgetWithText(GlassListRow, 'Charger'));
    lies(await ringed(t, find.text('Charger')), row);
  });

  testWidgets("within a table's row, off the words of an open one", (t) async {
    await show(
      t,
      SizedBox(
        width: 500,
        height: 300,
        child: GlassTable(
          columns: const [
            GlassTableColumn(label: Text('Order')),
            GlassTableColumn(label: Text('Total')),
          ],
          rows: [
            for (final id in ['A-104', 'A-105'])
              GlassTableRow(
                cells: [Text(id), const Text('12')],
                detail: const Text('Two field guides'),
                expanded: id == 'A-104',
                onExpansionChanged: (_) {},
              ),
          ],
        ),
      ),
    );
    final words = t.getRect(find.text('Two field guides'));
    final ring = await ringed(t, find.text('A-104'));
    expect(ring.isEmpty, isFalse);
    expect(ring.bottom, lessThan(words.top));
  });

  testWidgets("within a sidebar's place", (t) async {
    await show(
      t,
      SizedBox(
        width: 300,
        height: 340,
        child: GlassSidebar<int>(
          value: 0,
          onChanged: (_) {},
          sections: const [
            GlassSidebarSection(
              items: [
                GlassSidebarItem(
                  value: 0,
                  icon: SizedBox(),
                  label: Text('Home'),
                ),
                GlassSidebarItem(
                  value: 1,
                  icon: SizedBox(),
                  label: Text('Search'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final home = t.getRect(
      find
          .ancestor(of: find.text('Home'), matching: find.byType(DecoratedBox))
          .first,
    );
    await go(t, find.text('Search'));
    final there = await see(t),
        fill = there.colour(home.center),
        foot = home.bottomCenter + const Offset(40, 0);
    expect(there.colour(foot - const Offset(0, .5)), fill);
    expect(there.colour(foot - const Offset(0, 2.5)), fill);
    expect(there.colour(foot + const Offset(0, 1.5)), isNot(fill));
  });

  testWidgets("within a rail's place, off the name over it", (t) async {
    await show(
      t,
      SizedBox(
        height: 300,
        child: GlassTabBar.rail(
          index: 0,
          onChanged: (_) {},
          tabs: const [
            GlassTab(label: 'Home', icon: SizedBox.square(dimension: 20)),
            GlassTab(label: 'Search', icon: SizedBox.square(dimension: 20)),
          ],
        ),
      ),
    );
    final name = t.getRect(find.text('Home').first);
    final ring = await ringed(
      t,
      find.text('Search').first,
      then: LogicalKeyboardKey.arrowDown,
    );
    expect(ring.isEmpty, isFalse);
    expect(ring.top, greaterThanOrEqualTo(name.bottom));
  });

  testWidgets('round the wash of a link with a card, the card over it', (
    t,
  ) async {
    await show(
      t,
      Padding(
        padding: const EdgeInsets.only(top: 200, left: 200),
        child: GlassHoverCard(
          onPressed: () {},
          content: (context) => const SizedBox(width: 160, height: 60),
          child: const Text('Mara Chen'),
        ),
      ),
    );
    final words = t.getRect(find.text('Mara Chen'));
    final ring = await ringed(t, find.text('Mara Chen'));
    expect(ring.left, closeTo(words.left - 3 - 3.5, 1));
    expect(ring.right, closeTo(words.right + 3 + 3.5, 1));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    // The card's tail ends where the ring begins: over the middle of the words the ring is as blue as beside it.
    final there = await see(t), y = words.top - 4 - 1.5;
    expect(
      there.colour(Offset(words.center.dx, y)),
      there.colour(Offset(words.left + 6, y)),
    );
  });

  testWidgets('in the place of the dashes of a drop zone', (t) async {
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassFileDrop(label: const Text('Files'), onChoose: () {}),
      ),
    );
    final box = t.getRect(find.byType(GlassFileDrop));
    double darkest(Seen seen) =>
        [for (var x = 0.0; x < 40; x++) seen.at(box.topCenter + Offset(x, .8))]
            .reduce((a, b) => a < b ? a : b);
    expect(darkest(await see(t)), lessThan(225));
    await ringed(t, find.text('Files'));
    expect(darkest(await see(t)), greaterThan(250));
  });

  testWidgets('page dots tell a screen reader of their focus', (t) async {
    final reader = t.ensureSemantics();
    await show(t, GlassPageDots(count: 3, index: 0, onChanged: (_) {}));
    final dots = t.getSemantics(find.byType(GlassPageDots));
    expect(
      dots,
      isSemantics(isFocusable: true, isFocused: false, hasFocusAction: true),
    );
    final rest = await see(t);
    t.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.focus,
        nodeId: dots.id,
        viewId: t.view.viewId,
      ),
    );
    await t.pump();
    await t.pump();
    expect(
      t.getSemantics(find.byType(GlassPageDots)),
      isSemantics(isFocused: true),
    );
    // A key makes it seen.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect((await see(t)).changed(rest).isEmpty, isFalse);
    reader.dispose();
  });

  testWidgets(
    "a tree on a card has the room beside its rows over and under them",
    (t) async {
      final folders = RawTreeController<String>(
        roots: const ['Files', 'Maps'],
        childrenOf: (_) => const [],
      );
      addTearDown(folders.dispose);
      await show(
        t,
        SizedBox(
          width: 400,
          height: 300,
          child: GlassList(
            children: [
              GlassListSection(
                children: [
                  GlassTree<String>(
                    controller: folders,
                    labelOf: (folder) => folder,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      Rect row(String name) => t.getRect(
        find
            .ancestor(of: find.text(name), matching: find.byType(DecoratedBox))
            .first,
      );
      final card = t.getRect(find.byType(GlassListSection)),
          first = row('Files');
      final tree = t.getRect(find.byType(GlassTree<String>));
      expect(first.top - tree.top, first.left - tree.left);
      expect(tree.bottom - row('Maps').bottom, first.left - tree.left);
      expect(card.contains(first.topLeft), isTrue);
    },
  );
}
