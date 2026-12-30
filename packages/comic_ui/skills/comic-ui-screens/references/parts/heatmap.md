# Heatmap: `ComicHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`ComicBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`ComicTable`](table.md) for the figures themselves.

## How it is made

`ComicHeatmap(…)`

- `required List<List<double?>> values`: A list per row, in column order; null is a cell with no value, which the keys pass over.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: Its name, said first: Commits.
- `double? min`: The value of the lightest cell; null uses the lowest value.
- `double? max`: The value of the strongest colour; the highest value when null.
- `RawChartValueFormat? valueFormat`: How a value is written in the readout, the legend and for a screen reader.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `bool showLegend = true`: Whether the steps from min to max stand under the grid.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, and with null when none is picked.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a cell: dragOnly leaves a tap to a card that holds the heatmap.
- `VoidCallback? onShowTable`: Shows the values as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const ComicHeatmap(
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
