// A theme's line round its list rows is drawn round a row with room inside. A
// row whose contentPadding puts its words on its own edge lies bare in a
// column: the line would touch them.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

const _line = Color(0xFFFF0000);

Future<bool> _drawsLine(
  WidgetTester tester, {
  EdgeInsetsGeometry? padding,
  ExpressiveComponentThemeData? style,
}) async {
  const side = ExpressiveComponentThemeData(
    side: WidgetStatePropertyAll(BorderSide(color: _line, width: 2)),
  );
  await tester.pumpWidget(
    ExpressiveApp(
      theme: ExpressiveThemeData.baseline().copyWith(
        listTileTheme: style == null ? side : null,
      ),
      home: RepaintBoundary(
        key: const Key('page'),
        child: Center(
          child: ExpressiveSwitchRow(
            label: const Text('Row'),
            value: false,
            onChanged: (_) {},
            contentPadding: padding,
            style: style,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final page = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('page')),
  );
  return (await tester.runAsync(() async {
    final image = await page.toImage();
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    image.dispose();
    for (var i = 0; i < bytes.lengthInBytes; i += 4) {
      if (bytes.getUint32(i) == 0xFF0000FF) return true;
    }
    return false;
  }))!;
}

void main() {
  testWidgets("a list's row has the theme's line", (tester) async {
    expect(await _drawsLine(tester), isTrue);
    expect(
      await _drawsLine(
        tester,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      isTrue,
    );
  });

  testWidgets('a row with its words on its edge has none', (tester) async {
    expect(await _drawsLine(tester, padding: EdgeInsets.zero), isFalse);
  });

  testWidgets('its own style can still give it one', (tester) async {
    expect(
      await _drawsLine(
        tester,
        padding: EdgeInsets.zero,
        style: const ExpressiveComponentThemeData(
          side: WidgetStatePropertyAll(BorderSide(color: _line, width: 2)),
        ),
      ),
      isTrue,
    );
  });
}
