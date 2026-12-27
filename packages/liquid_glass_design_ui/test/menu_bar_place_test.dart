import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/unfold.dart' show UnfoldWords;

import 'scene.dart';

// Where a menu lies that comes out of a bar's button, beside where an iPhone's lies.
void main() {
  SceneBinding.instance;

  GlassBarItem more() => GlassBarItem.menu(
    icon: const SizedBox.square(dimension: 20),
    semanticLabel: 'More',
    menu: [
      for (final name in ['Share', 'Rename', 'Duplicate'])
        GlassMenuItem(label: name, onSelected: () {}),
    ],
  );

  Future<(Rect button, Rect menu)> open(
    WidgetTester t, {
    required bool head,
    required bool start,
    Size size = const Size(420, 912),
    EdgeInsets safe = const EdgeInsets.only(top: 68, bottom: 34),
    TextDirection way = TextDirection.ltr,
    double keys = 0,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final group = GlassButtonGroup(items: [more()]);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: safe,
          viewPadding: safe,
          viewInsets: EdgeInsets.only(bottom: keys),
        ),
        child: Directionality(
          textDirection: way,
          child: GlassScope(
            child: Overlay.wrap(
              child: Align(
                alignment: head ? Alignment.topCenter : Alignment.bottomCenter,
                child: head
                    ? GlassNavigationBar(
                        leading: [if (start) group],
                        trailing: [if (!start) group],
                      )
                    : GlassToolbar(
                        children: start
                            ? [group, const GlassBarSpacer()]
                            : [const GlassBarSpacer(), group],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final button = t.getRect(find.byType(GlassButtonGroup));
    await t.tap(find.bySemanticsLabel('More'));
    await t.pumpAndSettle();
    final menu = t.getRect(
      find.byWidgetPredicate((w) => w is UnfoldWords && w.content),
    );
    return (button, menu);
  }

  testWidgets(
    'out of the bar at the top it lies over the bar, level with its buttons',
    (t) async {
      for (final way in TextDirection.values) {
        for (final start in [false, true]) {
          final (button, menu) = await open(
            t,
            head: true,
            start: start,
            way: way,
          );
          final left = start == (way == TextDirection.ltr);
          expect(button.top, 68);
          expect(menu.top, 68);
          expect(menu.width, 250);
          expect(
            left ? button.left - menu.left : menu.right - button.right,
            moreOrLessEquals(start ? 1.7 : 3.7, epsilon: .01),
            reason: '$way, ${start ? 'start' : 'end'}',
          );
          await t.pumpWidget(const SizedBox());
        }
      }
    },
  );

  testWidgets('out of a bar at the foot it goes down to the safe area', (
    t,
  ) async {
    final (button, menu) = await open(t, head: false, start: true);
    expect(button.bottom, greaterThan(878));
    expect(menu.bottom, 878);
    expect(menu.left, moreOrLessEquals(button.left - 1.7, epsilon: .01));
    await t.pumpWidget(const SizedBox());
    // No further than the button itself where the safe area ends below it, as on a phone with a home button.
    final (low, over) = await open(
      t,
      head: false,
      start: true,
      size: const Size(375, 667),
      safe: const EdgeInsets.only(top: 20),
    );
    expect(over.bottom, low.bottom);
  });
}
