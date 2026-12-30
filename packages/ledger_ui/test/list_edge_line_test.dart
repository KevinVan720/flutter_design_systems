// The line round an open list runs past its chosen row: that row's tone
// reaches the paper's edge, and the line lies over it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

const _page = Key('page');

/// The colours of the page's pixels at [points].
Future<List<int>> _pixels(WidgetTester tester, List<Offset> points) async {
  final page = tester.renderObject<RenderRepaintBoundary>(find.byKey(_page));
  return (await tester.runAsync(() async {
    final image = await page.toImage();
    final bytes = (await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    final width = image.width;
    image.dispose();
    return [
      for (final p in points)
        bytes.getUint32((p.dy.floor() * width + p.dx.floor()) * 4),
    ];
  }))!;
}

Future<void> _show(WidgetTester tester, Widget field) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _page,
      child: LedgerApp(
        currency: 'USD',
        theme: LedgerThemeData.dark(),
        home: Align(
          alignment: const Alignment(0, -.6),
          child: SizedBox(width: 300, child: field),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('beside the chosen row of a select', (tester) async {
    await _show(
      tester,
      LedgerSelect<String>(
        labelText: 'Project',
        value: 'Open studio',
        items: const [
          LedgerSelectItem(value: 'Open studio', label: 'Open studio'),
          LedgerSelectItem(value: 'Field guide', label: 'Field guide'),
        ],
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Open studio'));
    await tester.pumpAndSettle();
    final list = find
        .ancestor(
          of: find.text('Field guide'),
          matching: find.byType(ClipRRect),
        )
        .first;
    final edge = tester.getRect(list);
    for (final row in ['Field guide', 'Open studio']) {
      final y = tester.getCenter(find.text(row).last).dy;
      final [start, inside, end] = await _pixels(tester, [
        Offset(edge.left, y),
        Offset(edge.left + 6, y),
        Offset(edge.right - 1, y),
      ]);
      expect(start, isNot(inside), reason: 'at the start of $row');
      expect(end, isNot(inside), reason: 'at the end of $row');
    }
  });
}
