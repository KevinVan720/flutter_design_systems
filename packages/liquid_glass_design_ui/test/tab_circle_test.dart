// The round pieces of a tab bar on a phone: the chosen tab's circle of a bar that has shrunk, and a search on glass of its own.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const size = Size(420, 500);
  late FocusNode focus;
  late TextEditingController words;
  late ScrollController page;
  late ValueNotifier<int> tab;

  Widget app({Brightness brightness = Brightness.light}) => stage(
    SizedBox.fromSize(
      size: size,
      child: Overlay.wrap(
        child: Stack(
          children: [
            ListView(
              controller: page,
              children: const [SizedBox(height: 4000)],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder(
                valueListenable: tab,
                builder: (context, index, _) => GlassTabBar(
                  index: index,
                  onChanged: (i) => tab.value = i,
                  controller: page,
                  shrinksOnScroll: true,
                  search: GlassSearchTab.field(
                    controller: words,
                    focusNode: focus,
                  ),
                  tabs: const [
                    GlassTab(label: 'Today', icon: _Wide()),
                    GlassTab(label: 'Places', icon: _Wide()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    brightness: brightness,
    size: size,
  );

  setUp(() {
    focus = FocusNode();
    words = TextEditingController();
    page = ScrollController();
    tab = ValueNotifier(0);
  });
  tearDown(() {
    focus.dispose();
    words.dispose();
    page.dispose();
    tab.dispose();
  });

  Future<Rect> shrunk(WidgetTester t, Widget app) async {
    await ready(t, size: size);
    await t.pumpWidget(app);
    await t.drag(find.byType(ListView), const Offset(0, -300));
    await t.pumpAndSettle();
    // The last built is the circle's.
    return t.getRect(find.byType(_Wide).last);
  }

  testWidgets(
    'an icon as wide as its place ends where it ends, on the glass of a bar that has shrunk',
    (t) async {
      final at = await shrunk(t, app()), seen = await see(t);
      expect(seen.colour(at.center)[0], lessThan(20), reason: 'the icon');
      for (final x in [at.left - 3, at.right + 3]) {
        final beside = seen.colour(Offset(x, at.center.dy)),
            under = seen.colour(Offset(x, at.center.dy + 6));
        for (var i = 0; i < 3; i++) {
          expect(beside[i], closeTo(under[i], 4));
        }
      }
    },
  );

  for (final dark in [false, true]) {
    testWidgets(
      'held, the light washes the chosen tab\'s icon, ${dark ? 'dark' : 'light'}',
      (t) async {
        final at = await shrunk(
          t,
          app(brightness: dark ? Brightness.dark : Brightness.light),
        );
        final rest = (await see(t)).colour(at.center);
        final finger = await t.startGesture(at.center);
        for (var i = 0; i < 20; i++) {
          await pass(t);
        }
        final held = (await see(t)).colour(at.center);
        // Apple's goes from (0, 122, 240) to (96, 184, 253); in the dark from (65, 211, 254) to (131, 238, 254), there ours is paler at rest.
        expect(held[0] - rest[0], dark ? closeTo(30, 12) : closeTo(96, 14));
        await finger.moveBy(const Offset(0, -200));
        await finger.up();
        await t.pumpAndSettle();
      },
    );
  }

  testWidgets(
    'the lens of a search is as large in the circle of a shrunk bar as beside the whole one',
    (t) async {
      await ready(t, size: size);
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      final whole = t.getRect(lens.first);
      await t.drag(find.byType(ListView), const Offset(0, -300));
      await t.pumpAndSettle();
      final shrunk = t.getRect(lens.first);
      // Apple's is 22.7 across, in the middle of its glass, in both.
      expect(whole.width * 16.4 / 20, closeTo(22.7, .1));
      expect(shrunk.size, whole.size);
      expect(shrunk.center.dx, closeTo(whole.center.dx, .1));
    },
  );

  testWidgets("an icon and its name lie as an iPhone's in the bar", (t) async {
    await ready(t, size: size);
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    final bar = t.getRect(find.byType(GlassTabBar)),
        icon = t.getRect(find.byType(_Wide).first),
        name = t.getRect(find.text('Today').first);
    // The icon's middle 7.2 above the bar's, the name's line from 7.7 under it.
    expect(icon.center.dy - bar.center.dy, closeTo(-7.2, .3));
    expect(name.top - bar.center.dy, closeTo(7.7, .4));
  });

  testWidgets(
    'held, the lens of a search all but fades, and is there again as the search opens',
    (t) async {
      await ready(t, size: size);
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      double shown() => t
          .widget<Opacity>(
            find.ancestor(of: lens.first, matching: find.byType(Opacity)).first,
          )
          .opacity;
      expect(shown(), 1);
      final finger = await t.startGesture(t.getCenter(lens.first));
      await t.pump();
      await t.pump(const Duration(milliseconds: 17));
      expect(shown(), .2);
      await finger.up();
      await t.pump();
      expect(shown(), 1);
      await t.pumpAndSettle();
    },
  );
}

// Of a bar's signs only the search's lens is drawn by the package.
final lens = find.byWidgetPredicate(
  (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_GlyphPainter',
);

// Thirty points wide, as Apple's house beside a name.
class _Wide extends StatelessWidget {
  const _Wide();

  @override
  Widget build(BuildContext context) => OverflowBox(
    maxWidth: 30,
    child: SizedBox(
      width: 30,
      height: 4,
      child: ColoredBox(color: IconTheme.of(context).color!),
    ),
  );
}
