// What stands in a face with square corners is cut on whole pixels, as the face
// is drawn: a soft edge there costs a browser a program for every kind of thing
// under it, when a list first moves.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadRetroDesktopFonts);

  for (final (name, style, cut) in [
    ('square', null, Clip.hardEdge),
    (
      'square, said as a radius',
      const RetroDesktopStyle(
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      Clip.hardEdge,
    ),
    (
      'cut',
      const RetroDesktopStyle(
        shape: WidgetStatePropertyAll(RetroDesktopBorder.bevelled(cut: 6)),
      ),
      Clip.antiAlias,
    ),
    (
      'round',
      const RetroDesktopStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      Clip.antiAlias,
    ),
  ]) {
    testWidgets('a card with $name corners', (tester) async {
      await tester.pumpWidget(
        RetroDesktopApp(
          home: Center(
            child: SizedBox(
              width: 200,
              child: RetroDesktopCard(style: style, child: const Text('Seeds')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final clip = tester.renderObject<RenderClipPath>(
        find
            .ancestor(of: find.text('Seeds'), matching: find.byType(ClipPath))
            .first,
      );
      expect(clip.clipBehavior, cut);
    });
  }
}
