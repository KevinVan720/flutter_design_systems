# Heatmap: `GlossHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`GlossBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`GlossTable`](table.md) for the figures themselves.

## How it is made

`GlossHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null for a cell without one.
- `required List<String> rowLabels`: Each row's name ("Mon").
- `required List<String> columnLabels`: The name of each column ("9 AM").
- `required String semanticLabel`: The name for a screen reader ("Glasses by hour").
- `double? min`: The lowest value of the scale; the least of `values` when null.
- `double? max`: The highest value of the scale; the greatest of `values` when null.
- `RawChartValueFormat? valueFormat`: How values are written.
- `String? semanticSummary`: A summary of the data for a screen reader.
- `bool showLegend = true`: Whether the scale is shown under the grid.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a cell.
- `VoidCallback? onShowTable`: Shows the values as a table, for a screen reader; null doesn't offer it.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const GlossHeatmap(
      semanticLabel: 'Commits',
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM'],
      // Commits per two hours; Friday at 5 PM has no data.
      values: [
        [4, 1, 2, 5, 3],
        [0, 3, 1, 6, 2],
        [2, 5, 3, 4, 1],
        [1, 2, 0, 5, 4],
        [3, 6, 2, 1, null],
      ],
    ),
  );
}
```
