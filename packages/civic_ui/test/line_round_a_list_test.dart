// The rows of a menu and of a field's list reach the edges of their panel. They never cover the line round it, however
// round the theme makes its corners: with corners of 16 the line had a gap at all four.
// ignore_for_file: implementation_imports
import 'dart:typed_data';

import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/list_option.dart';
import 'package:civic_ui/src/civic/parts/menu_row.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _scale = 4;
const _room = 12.0;

void main() {
  final panels = <String, (Widget, Widget)>{
    'a menu': (
      const CivicMenuPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CivicMenuRow(label: 'Name', states: {WidgetState.hovered}),
            CivicMenuRow(label: 'Date', states: {WidgetState.focused}),
          ],
        ),
      ),
      CivicMenuPanel(child: Container()),
    ),
    "a field's list": (
      const CivicOptionSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CivicListOption(label: 'A4', chosen: true, hovered: true),
            CivicListOption(label: 'Letter', chosen: false, focused: true),
          ],
        ),
      ),
      CivicOptionSurface(child: Container()),
    ),
  };

  for (final MapEntry(key: name, value: (full, bare)) in panels.entries) {
    for (final corner in [0.0, 8.0, 16.0]) {
      testWidgets('the line round $name is whole with corners of $corner', (
        tester,
      ) async {
        final (drawn, size) = await _draw(tester, corner, full);
        final (alone, _) = await _draw(tester, corner, bare, size: size);
        final width = ((size.width + 2 * _room) * _scale).round();
        int at(ByteData d, Offset p) {
          final i =
              ((p.dy * _scale).floor() * width + (p.dx * _scale).floor()) * 4;
          return d.getUint8(i);
        }

        // Along the middle of the line, all the way round.
        final middle = RRect.fromRectAndRadius(
          (const Offset(_room, _room) & size).deflate(.5),
          Radius.circular(corner == 0 ? 0 : corner - .5),
        );
        for (final part in (Path()..addRRect(middle)).computeMetrics()) {
          for (var i = 0.0; i < part.length; i += .5) {
            final p = part.getTangentForOffset(i)!.position;
            expect(at(drawn, p), closeTo(at(alone, p), 3), reason: '$p');
          }
        }
      });
    }
  }
}

final _shot = GlobalKey();

Future<(ByteData, Size)> _draw(
  WidgetTester tester,
  double corner,
  Widget panel, {
  Size? size,
}) async {
  final shapes = CivicThemeData.defaultShapeScheme;
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: CivicThemeData.light().copyWith(
        shapeScheme: shapes.copyWith(
          corners: shapes.corners.copyWith(small: corner),
        ),
      ),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: Padding(
            padding: const EdgeInsets.all(_room),
            child: size == null
                ? SizedBox(width: 240, child: panel)
                : SizedBox.fromSize(size: size, child: panel),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: _scale.toDouble());
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return (data!, Size(box.size.width - 2 * _room, box.size.height - 2 * _room));
}
