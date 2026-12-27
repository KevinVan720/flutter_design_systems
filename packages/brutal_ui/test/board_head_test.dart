// An icon button at the end of a column's head is drawn in the head's words'
// colour: the page's would be black on black.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  for (final data in [BrutalThemeData.light(), BrutalThemeData.dark()]) {
    final colors = data.colors;
    testWidgets('a button on the head stands out: ${colors.brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        BrutalApp(
          theme: data,
          home: SizedBox(
            height: 400,
            child: BrutalBoard<String>(
              columns: [
                RawBoardColumn(
                  id: 'todo',
                  label: 'To do',
                  items: const ['Order paper'],
                  trailing: BrutalIconButton.plain(
                    icon: const Icon(LucideIcons.plus),
                    onPressed: () {},
                    tooltip: 'Add',
                  ),
                ),
              ],
              labelOf: (item) => item,
              itemBuilder: (context, item) => Text(item),
              onMove: (move) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Color? glyph() =>
          IconTheme.of(tester.element(find.byIcon(LucideIcons.plus))).color;
      expect(glyph(), colors.paper);
      final finger = await tester.startGesture(
        tester.getCenter(find.byIcon(LucideIcons.plus)),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(glyph(), colors.foreground, reason: 'held down');
      await finger.up();
    });
  }
}
