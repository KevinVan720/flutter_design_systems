// Controls joined into one row share a line, for a finger too.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final (name, row) in [
    (
      'icon buttons',
      const AntCompact(
        children: [
          AntButton.icon(
            icon: AntIcon(AntIcons.zoomOutOutlined),
            semanticLabel: 'Zoom out',
            onPressed: _nothing,
          ),
          AntButton.icon(
            icon: AntIcon(AntIcons.zoomInOutlined),
            semanticLabel: 'Zoom in',
            onPressed: _nothing,
          ),
        ],
      ),
    ),
    (
      'short choices',
      AntRadioGroup<int>.buttons(
        options: const [1, 2],
        groupValue: 1,
        labelOf: (option) => '$option',
        onChanged: (_) {},
      ),
    ),
  ]) {
    testWidgets('$name touch', (tester) async {
      await show(tester, row);
      final pieces = find.byType(AntSurface);
      expect(pieces, findsNWidgets(2));
      expect(
        tester.getRect(pieces.at(1)).left,
        lessThanOrEqualTo(tester.getRect(pieces.at(0)).right),
      );
    }, variant: TargetPlatformVariant.all());
  }

  testWidgets('the chosen one keeps its whole line as another is held', (
    tester,
  ) async {
    await show(
      tester,
      AntRadioGroup<String>.buttons(
        options: const ['List', 'Grid'],
        groupValue: 'List',
        labelOf: (option) => option,
        onChanged: (_) {},
      ),
    );
    final chosen = tester.getRect(find.byType(AntSurface).first);
    final at = chosen.centerRight - const Offset(1, 0);
    final line = await pixel(tester, at);
    final mouse = await tester.startGesture(
      tester.getCenter(find.text('Grid')),
      kind: PointerDeviceKind.mouse,
    );
    // As in a browser, where a press gives the focus.
    Focus.of(tester.element(find.text('Grid'))).requestFocus();
    await tester.pumpAndSettle();
    expect(await pixel(tester, at), line);
    await mouse.up();
  });
}

void _nothing() {}
