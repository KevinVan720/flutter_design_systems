// In a round theme a checkbox keeps a square's corners: round, it reads as a
// radio. A style of its own still says otherwise.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCorners;

const _picture = ValueKey('picture');

/// The box, 24 wide, in a theme whose corners come to [corner] at its size,
/// drawn.
Future<Uint8List> _drawn(
  WidgetTester tester,
  double corner, {
  bool value = false,
  BrutalStyle? style,
}) async {
  await tester.pumpWidget(
    BrutalApp(
      key: UniqueKey(),
      home: Center(
        child: Builder(
          builder: (context) => BrutalTheme(
            data: BrutalTheme.of(context).copyWith(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  corner * BrutalTheme.of(context).controlHeight / 24,
                ),
              ),
            ),
            child: RepaintBoundary(
              key: _picture,
              child: BrutalCheckbox(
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
          style: const BrutalStyle(
            corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
          ),
        ),
        isNot(held),
      );
    });
  }
}
