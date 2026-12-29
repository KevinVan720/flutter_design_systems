// The depth in a key's style models the key: a flatter body with less light on it
// under 1, a rounder one with more over it. It moved only the faint shadow under the
// key, so between 0.4 and 1.7 one saw no difference. At 1 a key is Gloss's own.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import 'state_paint.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final filled in [false, true]) {
      final name = '${filled ? 'filled' : 'white'} key in ${brightness.name}';
      testWidgets('a $name', (tester) async {
        // The key's face alone, clear of its round ends: the shadow shows there.
        Future<StatePaint> face(double? depth) async {
          final theme = GlossThemeData.jade(brightness);
          final style = depth == null
              ? null
              : GlossStyle(depth: WidgetStatePropertyAll(depth));
          const label = Text('Save');
          await tester.pumpWidget(
            stage(
              GlossApp(
                theme: theme,
                darkTheme: theme,
                home: Center(
                  child: filled
                      ? GlossButton.filled(
                          onPressed: () {},
                          style: style,
                          child: label,
                        )
                      : GlossButton(
                          onPressed: () {},
                          style: style,
                          child: label,
                        ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final key = tester.getRect(find.byType(GlossSurface).first);
          return paintOf(
            tester,
            find.byType(GlossSurface).first,
            around: -key.height / 4,
          );
        }

        final own = await face(null);
        expect((await face(1)).since(own).most, 0);
        var before = await face(.4);
        expect(before.since(own).most, greaterThan(4));
        for (final depth in [.7, 1.0, 1.4, 1.7]) {
          final next = await face(depth);
          expect(next.since(before).most, greaterThan(1), reason: '$depth');
          before = next;
        }
        expect(before.since(own).most, greaterThan(4));
      });
    }
  }
}
