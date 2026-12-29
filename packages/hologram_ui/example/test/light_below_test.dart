// The light under a raised part ends softly to either side. Deeper than at rest
// (HologramEffects.rise over 1) it was cut off in a line at each end. The example's
// own test, for a package's tests can't load its shader.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

const _shot = ValueKey('shot');
const _card = Size(320, 120);
const _room = 30.0;

/// The light in the row [below] the card, from its middle to the right.
Future<List<int>> _row(WidgetTester tester, double rise, double below) async {
  final theme = HologramThemeData.dark().copyWith(
    effects: HologramEffects(rise: rise, bloom: 0),
  );
  await tester.pumpWidget(
    HologramApp(
      theme: theme,
      darkTheme: theme,
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: Padding(
            padding: const EdgeInsets.all(_room),
            child: HologramSurface(
              kind: HologramSurfaceKind.plane,
              radius: 14,
              child: SizedBox.fromSize(size: _card),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  return (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = (await image.toByteData())!;
    final y = (_room + _card.height + below).floor();
    final row = [
      for (var x = image.width ~/ 2; x < image.width; x++)
        bytes.getUint8((y * image.width + x) * 4 + 3),
    ];
    image.dispose();
    return row;
  }))!;
}

void main() {
  setUpAll(() async {
    expect(await HologramProgram.load(), isNotNull);
  });

  for (final rise in [1.3, 1.6, 2.0]) {
    testWidgets('the light under a card at a rise of $rise', (tester) async {
      final row = await _row(tester, rise, 3);
      expect(row.first, greaterThan(24), reason: 'light under the middle');
      expect(row.last, lessThan(3), reason: 'none beside the card');
      var steepest = 0;
      for (var i = 1; i < row.length; i++) {
        final step = (row[i] - row[i - 1]).abs();
        if (step > steepest) steepest = step;
      }
      expect(steepest / row.first, lessThan(.16), reason: '$row');
    });
  }
}
