# Heatmap: `AuroraHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`AuroraBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`AuroraTable`](table.md) for the figures themselves.

## How it is made

`AuroraHeatmap(…)`

- `required List<List<double?>> values`: The values by row and then by column; null for a missing one.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `double? min`: The value of the faintest colour; null takes the lowest one.
- `double? max`: The value of the strongest colour; null takes the highest one.
- `double cellHeight = 28`: The height of a row.
- `AuroraChartValueFormat? valueFormat`: How the values are written.
- `AuroraHeatmapCell? highlighted`: The cell that is lit while no other is chosen, such as today.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `bool showLegend = true`: Whether a legend below shows the colours, with the lowest and the highest value.
- `AuroraChartInteraction interaction = AuroraChartInteraction.tapAndDrag`: Which touches and clicks choose a cell.
- `ValueChanged<AuroraHeatmapCell?>? onActiveCellChanged`: Called with the chosen cell, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Shows the values as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    child: const AuroraHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
