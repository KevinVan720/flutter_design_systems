# Heatmap: `MinimalHeatmap.grid`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`MinimalTable`](table.md) for the figures themselves.

## How it is made

`MinimalHeatmap.grid(…)`

- `required List<List<double?>> values`: The values of `MinimalHeatmap.grid`, a list for each row; null for an empty cell.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader; when null, how many days have something, such as "71 of 81 days kept".
- `double? min`: The value of the lightest cell; null uses the lowest value.
- `double? max`: The value of the darkest cell; null uses the highest value.
- `RawChartValueFormat? valueFormat`: How a value is written, such as with a unit; null writes only the number.
- `RawChartFormat? formatValue`: The text of a value, in place of `valueFormat`.
- `RawHeatmapCell? highlight`: A cell with a ring around it, such as today's.
- `bool legend = true`: Whether the colours are explained below it.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `String? emptyLabel`: Shown when there are no values; "No data" when null.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called with the cell that is picked, or with null when none is.
- `VoidCallback? onShowTable`: Called when somebody asks a screen reader for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches pick a cell.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalHeatmap.grid(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
