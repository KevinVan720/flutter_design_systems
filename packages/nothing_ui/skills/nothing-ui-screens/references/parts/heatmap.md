# Heatmap: `NothingHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`NothingBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`NothingTable`](table.md) for the figures themselves.

## How it is made

`NothingHeatmap(…)`

- `required List<List<double?>> values`: The values, one list for each row. Null marks a missing value.
- `required List<String> rowLabels`: The labels of the rows.
- `required List<String> columnLabels`: The labels of the columns.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double? min`: The low end of the scale. By default the smallest value.
- `double? max`: The high end of the scale. By default the largest value.
- `double cellHeight = 28`: How high a row is. The columns share the width.
- `NothingChartValueFormat? valueFormat`: How the value of the picked cell is written.
- `NothingHeatmapCell? highlighted`: The cell with a ring while no other is picked, for example the current hour.
- `String? semanticSummary`: What a screen reader reads for the whole chart.
- `NothingChartInteraction interaction = NothingChartInteraction.tapAndDrag`: Which presses pick a cell. A pointer over a cell and the arrow keys always do.
- `ValueChanged<NothingHeatmapCell?>? onActiveCellChanged`: Called with the chosen cell, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the data as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: const NothingHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
