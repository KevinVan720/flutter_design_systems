import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A word shorter than its place in a bar: Bold, Italic and Underline as a letter each.
void main() {
  SceneBinding.instance;

  Widget bar({bool lone = false}) => Align(
    alignment: Alignment.bottomCenter,
    child: GlassToolbar(
      children: [
        GlassButtonGroup(
          items: [
            for (final letter in lone ? ['B'] : ['B', 'I', 'U'])
              GlassBarItem(
                label: Text(letter),
                semanticLabel: letter,
                selected: letter == 'B',
                onPressed: () {},
              ),
          ],
        ),
      ],
    ),
  );

  for (final way in TextDirection.values) {
    for (final lone in [false, true]) {
      testWidgets(
        'a letter stands in the middle of its ${lone ? 'button' : 'place in a group'}, ${way.name}',
        (t) async {
          await ready(t);
          await t.pumpWidget(
            stage(
              Directionality(
                textDirection: way,
                child: bar(lone: lone),
              ),
              color: const Color(0xFFFFFFFF),
              brightness: Brightness.light,
            ),
          );
          await t.pumpAndSettle();
          for (final letter in lone ? ['B'] : ['B', 'I', 'U']) {
            final place = find.ancestor(
              of: find.text(letter),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is ConstrainedBox &&
                    w.constraints.minWidth == w.constraints.minHeight &&
                    w.constraints.minWidth > 20,
              ),
            );
            expect(
              t.getCenter(find.text(letter)).dx,
              moreOrLessEquals(t.getCenter(place.first).dx, epsilon: .5),
              reason: letter,
            );
          }
        },
      );
    }
  }
}
