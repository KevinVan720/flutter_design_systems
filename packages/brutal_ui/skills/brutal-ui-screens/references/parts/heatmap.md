# Heatmap: `BrutalHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`BrutalBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`BrutalTable`](table.md) for the figures themselves.

## How it is made

`BrutalHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null for a cell without one.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader, such as "Glasses by hour".
- `double? min`: The value with the palest colour; null uses the least one.
- `double? max`: The value with the strongest colour; null uses the greatest one.
- `RawChartValueFormat? valueFormat`: How a value is written.
- `String? semanticSummary`: A sentence about the values for a screen reader; null uses a count of them.
- `bool showLegend = true`: Whether the five colours are explained below the grid.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the selected cell, or null for none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which taps and drags select a cell.
- `VoidCallback? onShowTable`: Shows the values as a table, for a screen reader; null doesn't offer it.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const BrutalHeatmap(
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
