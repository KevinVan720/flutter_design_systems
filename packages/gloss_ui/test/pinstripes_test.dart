// Pinstripes show on a dark page as on a light one. They were dark lines on both,
// and in dark mode one saw a plain page.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import 'state_paint.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the page in ${brightness.name} mode', (tester) async {
      // The picture has a pixel to a point, and lines are drawn for the screen's.
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final color = GlossThemeData.jade(brightness).colors.page;
      const page = ValueKey('page');
      Future<StatePaint> shown(GlossPageTexture texture) async {
        await tester.pumpWidget(
          stage(
            Center(
              child: SizedBox(
                key: page,
                width: 120,
                height: 60,
                child: texture.page(color, const SizedBox.expand()),
              ),
            ),
          ),
        );
        return paintOf(tester, find.byKey(page), around: -2);
      }

      final plain = await shown(GlossPageTexture.plain);
      final striped = await shown(GlossPageTexture.pinstripes());
      expect(striped.since(plain).most, inInclusiveRange(4, 24));
    });
  }
}
