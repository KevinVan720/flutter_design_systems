import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void main() {
  testWidgets('segments and toggles are as high as their style says', (
    tester,
  ) async {
    const options = [
      NothingSegment(value: 1, label: 'Board'),
      NothingSegment(value: 2, label: 'List'),
    ];
    Future<List<double>> heights(NothingStyle? style) async {
      await show(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            NothingSegmentedButton<int>(
              segments: options,
              value: 1,
              style: style,
              onChanged: (_) {},
            ),
            NothingToggleGroup<int>(
              options: options,
              selected: const {1},
              style: style,
              onSelectionChanged: (_) {},
            ),
          ],
        ),
      );
      return [
        for (final bank in [
          find.byType(NothingSegmentedButton<int>),
          find.byType(NothingToggleGroup<int>),
        ])
          tester
              .getSize(
                find
                    .descendant(of: bank, matching: find.byType(NothingSurface))
                    .first,
              )
              .height,
      ];
    }

    expect(await heights(null), [36, 36]);
    expect(
      await heights(
        const NothingStyle(minimumSize: WidgetStatePropertyAll(Size(0, 44))),
      ),
      [44, 44],
    );
  });
}
