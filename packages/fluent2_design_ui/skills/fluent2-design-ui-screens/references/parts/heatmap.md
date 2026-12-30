# Heatmap: `Fluent2Heatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`Fluent2BarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`Fluent2Table`](table.md) for the figures themselves.

## How it is made

`Fluent2Heatmap(…)`

- `required List<List<double?>> values`: A list per row, in column order; null is a cell with no value, which the keys pass over.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: Its name, said first: Commits.
- `double? min`: The value with the palest colour; the lowest one given when null.
- `double? max`: The value with the strongest colour; the highest one given when null.
- `RawChartValueFormat? valueFormat`: How a value is written in the readout, the legend and for a screen reader.
- `String? semanticSummary`: A summary of the data for a screen reader; when null, one is made from the values.
- `bool showLegend = true`: Whether the steps from min to max stand under the grid.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null when none is.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a cell: dragOnly leaves a tap to a card that holds the heatmap.
- `VoidCallback? onShowTable`: Shows the values as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const Fluent2Heatmap(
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
