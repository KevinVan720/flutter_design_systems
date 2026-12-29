// In a round theme a checkbox keeps a square's corners: round, it reads as a
// radio. A style of its own still says otherwise.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerScale, RawCorners;

const _picture = ValueKey('picture');

/// The box in a theme whose corners are [corner], drawn.
Future<Uint8List> _drawn(
  WidgetTester tester,
  double corner, {
  bool value = false,
  MinimalStyle? style,
}) async {
  await tester.pumpWidget(
    MinimalApp(
      key: UniqueKey(),
      home: Center(
        child: Builder(
          builder: (context) => MinimalTheme(
            data: MinimalTheme.of(context).copyWith(
              shapeScheme: MinimalTheme.of(context).shapeScheme.copyWith(
                corners: RawCornerScale(
                  extraSmall: corner,
                  small: corner,
                  medium: corner,
                  large: corner,
                  extraLarge: corner,
                ),
              ),
            ),
            child: RepaintBoundary(
              key: _picture,
              child: MinimalCheckbox(
                value: value,
                onChanged: (_) {},
                semanticLabel: 'Box',
                style: style,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final bytes = await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byKey(_picture))
        .toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

void main() {
  for (final value in [false, true]) {
    testWidgets('a ${value ? 'checked' : 'plain'} box in a round theme', (
      tester,
    ) async {
      final held = await _drawn(tester, 5, value: value);
      expect(await _drawn(tester, 16, value: value), held);
      expect(await _drawn(tester, 2, value: value), isNot(held));
      expect(
        await _drawn(
          tester,
          16,
          value: value,
          style: const MinimalStyle(
            corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
          ),
        ),
        isNot(held),
      );
    });
  }
}
