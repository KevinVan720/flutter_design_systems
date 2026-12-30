// Tiles with a line of their past values can say how tall they are, so a row of them is as tall as its tallest.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

const _tiles = [
  HologramStat(
    label: 'Revenue',
    value: '12,400',
    comparison: 'vs last month',
    history: [8, 9, 11, 10, 12],
  ),
  HologramStat(label: 'Focus time', value: '15h 45m'),
];

void main() {
  setUpAll(loadSora);

  testWidgets('a row of tiles is as tall as its tallest', (tester) async {
    await pumpHost(
      tester,
      SizedBox(
        width: 560,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final tile in _tiles) Expanded(child: tile)],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final first = tester.getSize(find.byType(HologramStat).first);
    final last = tester.getSize(find.byType(HologramStat).last);
    expect(first, last);
    expect(first.height, greaterThan(100));
    // The line runs from edge to edge of what is on the tile.
    expect(tester.getSize(find.byType(HologramSparkline)).width, 280 - 2 * 16);
  });

  testWidgets('a tile with no width given has a line of 160', (tester) async {
    await pumpHost(
      tester,
      Row(mainAxisSize: MainAxisSize.min, children: [_tiles.first]),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(HologramSparkline)).width, 160);
  });
}
