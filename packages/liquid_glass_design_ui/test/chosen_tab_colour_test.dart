// The chosen tab's sign and the place under it over fourteen pages of one colour, light and dark, beside Apple's.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The page; the sign and the place on Apple's own tab bar over it (SwiftUI's TabView on an iPhone Air's simulator, iOS 27.2).
const _light = [
  (0xFFFFFFFF, [0, 130, 248], [235, 235, 235]),
  (0xFF000000, [0, 93, 199], [98, 98, 98]),
  (0xFF404040, [0, 102, 211], [134, 134, 134]),
  (0xFF808080, [0, 112, 224], [169, 169, 169]),
  (0xFFC0C0C0, [0, 122, 236], [203, 203, 203]),
  (0xFF78B4F0, [0, 109, 220], [134, 202, 240]),
  (0xFF6E823C, [0, 110, 221], [153, 176, 96]),
  (0xFF141E3C, [0, 95, 202], [104, 115, 150]),
  (0xFFC81E1E, [0, 120, 234], [244, 95, 95]),
  (0xFFFAD228, [0, 129, 246], [239, 215, 25]),
  (0xFF0088FF, [0, 88, 192], [32, 186, 242]),
  (0xFFFF9500, [0, 126, 242], [241, 174, 7]),
  (0xFF34C759, [0, 98, 205], [65, 230, 107]),
  (0xFF5A3CA0, [0, 106, 216], [158, 124, 238]),
];
const _dark = [
  (0xFFFFFFFF, [85, 230, 255], [143, 143, 143]),
  (0xFF000000, [6, 151, 255], [10, 10, 10]),
  (0xFF404040, [36, 181, 255], [60, 60, 60]),
  (0xFF808080, [59, 204, 255], [99, 99, 99]),
  (0xFFC0C0C0, [75, 220, 255], [127, 127, 127]),
  (0xFF78B4F0, [105, 250, 255], [55, 129, 203]),
  (0xFF6E823C, [28, 173, 255], [81, 107, 14]),
  (0xFF141E3C, [38, 183, 255], [20, 34, 80]),
  (0xFFC81E1E, [6, 151, 255], [254, 10, 10]),
  (0xFFFAD228, [29, 174, 255], [181, 136, 0]),
  (0xFF0088FF, [119, 255, 255], [0, 120, 247]),
  (0xFFFF9500, [21, 166, 255], [232, 100, 0]),
  (0xFF34C759, [44, 189, 255], [0, 164, 24]),
  (0xFF5A3CA0, [82, 227, 255], [89, 47, 190]),
];

void main() {
  SceneBinding.instance;
  const size = Size(420, 200);

  Widget bar(int page, {required bool dark, bool contrast = false}) => stage(
    SizedBox(
      width: 370,
      child: GlassTabBar(
        index: 1,
        onChanged: (_) {},
        tabs: const [
          GlassTab(label: 'Today', icon: _Block()),
          GlassTab(label: 'Places', icon: _Block()),
          GlassTab(label: 'You', icon: _Block()),
        ],
      ),
    ),
    color: Color(page),
    brightness: dark ? Brightness.dark : Brightness.light,
    contrast: contrast,
    size: size,
  );

  for (final dark in [false, true]) {
    testWidgets('as Apple\'s over every page, ${dark ? 'dark' : 'light'}', (
      t,
    ) async {
      await ready(t, size: size);
      for (final (page, sign, place) in dark ? _dark : _light) {
        await t.pumpWidget(bar(page, dark: dark));
        await t.pumpAndSettle();
        final seen = await see(t), at = t.getRect(find.byType(_Block).at(1));
        final got = seen.colour(at.center),
            under = seen.colour(at.centerRight + const Offset(8, 0));
        final why = page.toRadixString(16);
        for (var i = 0; i < 3; i++) {
          expect(got[i], closeTo(sign[i], 10), reason: 'the sign, $why');
          expect(under[i], closeTo(place[i], 2), reason: 'the place, $why');
        }
      }
    });
  }

  testWidgets(
    'for someone who asks for more contrast its name and sign are held',
    (t) async {
      await ready(t, size: size);
      double lum(List<int> c) =>
          Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
      for (final dark in [false, true]) {
        for (final (page, _, _) in dark ? _dark : _light) {
          await t.pumpWidget(bar(page, dark: dark, contrast: true));
          await t.pumpAndSettle();
          final seen = await see(t), at = t.getRect(find.byType(_Block).at(1));
          final a = lum(seen.colour(at.center)),
              b = lum(seen.colour(at.centerRight + const Offset(8, 0)));
          expect(
            (math.max(a, b) + .05) / (math.min(a, b) + .05),
            greaterThan(4.5),
            reason: '${page.toRadixString(16)}, dark: $dark',
          );
        }
      }
    },
  );
}

class _Block extends StatelessWidget {
  const _Block();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: ColoredBox(color: IconTheme.of(context).color!),
  );
}
