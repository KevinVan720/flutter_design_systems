# Heatmap: `WeHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`WeBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`WeTable`](table.md) for the figures themselves.

## How it is made

`WeHeatmap(…)`

- `required List<List<double?>> values`: The values by row, then by column; null where one is missing.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `double? min`: The value of the faintest green; null, the least of the values.
- `double? max`: The value of the strongest green; null, the greatest of the values.
- `double cellHeight = 28`: How high a row is. The columns share the width.
- `WeChartValueFormat? valueFormat`: How values are written.
- `WeHeatmapCell? highlighted`: The cell that has the line while none is picked: this hour, today.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: Which touches and clicks pick a cell. A pointer over it and the arrow keys always do.
- `ValueChanged<WeHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader. Null, not offered.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: const WeHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
