// An empty tick box on a dark panel can be seen: its key has no legend, and a
// cap of the panel's own tone hides it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  final theme = StudioThemeData.dark();
  testWidgets('an empty box in dark mode', (tester) async {
    await tester.pumpWidget(
      StudioApp(
        theme: theme,
        home: RepaintBoundary(
          key: const Key('page'),
          child: ColoredBox(
            color: theme.colors.panel,
            child: Center(
              child: StudioCheckbox(value: false, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final cap = await tester.runAsync(() async {
      final page = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('page')),
      );
      final image = await page.toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      final at = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
      image.dispose();
      return Color.fromARGB(
        255,
        bytes.getUint8(at),
        bytes.getUint8(at + 1),
        bytes.getUint8(at + 2),
      );
    });
    final seen =
        (cap!.computeLuminance() + 0.05) /
        (theme.colors.panel.computeLuminance() + 0.05);
    expect(seen, greaterThan(1.5));
  });
}
