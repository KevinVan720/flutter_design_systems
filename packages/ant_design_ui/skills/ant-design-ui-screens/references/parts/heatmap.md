# Heatmap: `AntHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`AntBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`AntTable`](table.md) for the figures themselves.

## How it is made

`AntHeatmap(…)`

- `required List<List<double?>> values`: The values by row, then by column; null where one is missing.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `double? min`: The value of the palest colour; null, the least of the values.
- `double? max`: The value of the darkest colour; null, the greatest of the values.
- `double cellHeight = 28`: How high a row is.
- `AntChartValueFormat? valueFormat`: How values are written.
- `AntHeatmapCell? highlighted`: The cell that has the ring while none is picked: this hour, today.
- `bool showLegend = false`: Whether a strip over it says what the colours stand for.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which touches and clicks pick a cell.
- `ValueChanged<AntHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

// Commits per two hours, Monday to Friday; Friday at 5 PM has no data.
const _commits = <List<double?>>[
  [2, 0, 5, 4, 3, 6],
  [1, 6, 0, 2, 0, 4],
  [0, 3, 6, 1, 4, 2],
  [3, 2, 4, 0, 1, 5],
  [2, 5, 3, 4, null, 1],
];

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: const AntHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
