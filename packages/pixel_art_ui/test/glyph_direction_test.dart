// A glyph that points along the reading direction is mirrored once right to
// left, by the set or by the icon, never by both.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  Future<List<int>> drawn(
    WidgetTester tester,
    TextDirection direction,
    Widget Function(BuildContext context) glyph,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      PixelApp(
        home: Center(
          child: Directionality(
            textDirection: direction,
            child: RepaintBoundary(
              key: key,
              child: Builder(builder: glyph),
            ),
          ),
        ),
      ),
    );
    return (await tester.runAsync(() async {
      final box = key.currentContext!.findRenderObject()!;
      final image = await (box as RenderRepaintBoundary).toImage();
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      return bytes;
    }))!;
  }

  for (final (role, icon) in [
    (RawGlyph.forward, PixelIcons.forward),
    (RawGlyph.back, PixelIcons.back),
    (RawGlyph.chevronEnd, PixelIcons.chevronEnd),
  ]) {
    testWidgets('${role.name} points the way the page is read', (tester) async {
      Widget glyph(BuildContext context) => PixelTheme.glyph(context, role);
      Widget own(BuildContext context) => PixelIcon(icon);
      final ltr = await drawn(tester, TextDirection.ltr, glyph);
      final rtl = await drawn(tester, TextDirection.rtl, glyph);
      expect(rtl, isNot(ltr));
      expect(rtl, await drawn(tester, TextDirection.rtl, own));
      expect(ltr, await drawn(tester, TextDirection.ltr, own));
    });
  }
}
