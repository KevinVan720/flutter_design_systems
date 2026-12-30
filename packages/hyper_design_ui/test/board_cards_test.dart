// A card on a board is seen on its column, whatever colours a theme has.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  final light = HyperThemeData.light(), dark = HyperThemeData.dark();
  for (final (name, theme) in [
    ('light', light),
    ('dark', dark),
    (
      'grey cards on a white page',
      light.copyWith(
        colors: light.colors.copyWith(
          page: const Color(0xFFFFFFFF),
          card: const Color(0xFFF2F2F2),
        ),
      ),
    ),
    (
      'dim cards on a black page',
      dark.copyWith(
        colors: dark.colors.copyWith(card: const Color(0xFF1C1C1C)),
      ),
    ),
  ]) {
    testWidgets(name, (tester) async {
      await show(
        tester,
        theme: theme,
        SizedBox(
          height: 300,
          child: HyperBoard<String>(
            columns: const [
              RawBoardColumn(id: 'todo', label: 'To do', items: ['Poster']),
            ],
            labelOf: (item) => item,
            itemBuilder: (context, item) => Text(item),
            onMove: (_) {},
          ),
        ),
      );
      // From the card up: its own face, then the column's.
      final faces = tester
          .widgetList<HyperSurface>(
            find.ancestor(
              of: find.text('Poster'),
              matching: find.byType(HyperSurface),
            ),
          )
          .map((surface) => surface.face.fill)
          .toList();
      final column = Color.alphaBlend(faces[1], theme.colors.page);
      final card = Color.alphaBlend(faces[0], column);
      expect(
        card.computeLuminance(),
        greaterThan(column.computeLuminance()),
        reason: '$card on $column',
      );
      // At least as far apart as white and the light column's F4F4F4.
      expect((card.r - column.r).abs() * 255, greaterThan(8));
    });
  }
}
