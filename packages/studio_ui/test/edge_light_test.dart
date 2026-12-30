// The thin light along the edge of a key, a panel and a card is the frame between two
// rounded boxes. As a path, a browser made a picture of it in every frame of a scroll.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final (name, part) in [
      ('a button', StudioButton(const Text('Send'), onPressed: () {})),
      ('a card', const StudioDisplay(child: Text('Today'))),
      ('a panel', const StudioPanel(child: Text('Today'))),
    ]) {
      testWidgets(
        'the light along the edge of $name is no path, ${brightness.name}',
        (tester) async {
          await tester.pumpWidget(
            StudioApp(
              brightness: brightness,
              home: Align(child: SizedBox(width: 300, child: part)),
            ),
          );
          await tester.pumpAndSettle();
          final box = tester.renderObject(find.byWidget(part));
          expect(box, isNot(paints..path()));
          // A card has none in light mode.
          if (part is! StudioDisplay || brightness == Brightness.dark) {
            expect(box, paints..drrect());
          }
        },
      );
    }
  }
}
