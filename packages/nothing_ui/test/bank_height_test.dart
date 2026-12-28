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
      // The chosen piece stands 2 inside its pill.
      return [
        for (final words in find.text('Board').evaluate())
          tester
                  .getRect(
                    find
                        .ancestor(
                          of: find.byWidget(words.widget),
                          matching: find.byType(NothingSurface),
                        )
                        .first,
                  )
                  .height +
              4,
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
