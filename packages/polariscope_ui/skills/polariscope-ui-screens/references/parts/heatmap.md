# Heatmap: `PolariscopeHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`PolariscopeBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`PolariscopeTable`](table.md) for the figures themselves.

## How it is made

`PolariscopeHeatmap(…)`

- `required List<List<double?>> values`: The grid of values, a row at a time; null: no value.
- `required List<String> rowLabels`: The rows' names.
- `required List<String> columnLabels`: The columns' names.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double? min`: The scale's low end; null: the smallest value.
- `double? max`: The scale's high end; null: the largest value.
- `String Function(double)? formatValue`: How a value is written in the readout.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader.
- `bool showLegend = true`: Whether the scale's key stands under the grid: its steps, with the least and the greatest value at their ends.
- `ValueChanged<PolariscopeHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: const PolariscopeHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
