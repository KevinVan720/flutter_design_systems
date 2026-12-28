import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The words of a list's rows begin on one line whatever stands before them.
void main() {
  for (final desk in [false, true]) {
    testWidgets(
      'words after a check begin where they do after a picture, ${desk ? 'on a Mac' : 'on a phone'}',
      (t) async {
        await ready(t);
        final list = GlassListSection(
          children: [
            GlassListRow(
              leading: GlassCheckCircle(value: false, onChanged: (_) {}),
              title: const Text('Proof the map'),
            ),
            GlassListRow(
              leading: GlassAvatar(size: desk ? 28 : 36, initials: 'MR'),
              title: const Text('Maya Reed'),
            ),
          ],
        );
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 380,
              child: desk
                  ? GlassSizes.desktop(child: list)
                  : GlassSizes.touch(child: list),
            ),
          ),
        );
        await t.pumpAndSettle();
        final check = t.getRect(find.byType(GlassCheckCircle)),
            face = t.getRect(find.byType(GlassAvatar));
        expect(check.center.dx, closeTo(face.center.dx, .6));
        expect(
          t.getTopLeft(find.text('Proof the map')).dx,
          t.getTopLeft(find.text('Maya Reed')).dx,
        );
      },
    );
  }
}
