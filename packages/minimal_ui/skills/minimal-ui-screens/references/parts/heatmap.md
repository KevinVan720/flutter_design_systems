# Heatmap: `MinimalHeatmap.grid`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`MinimalTable`](table.md) for the figures themselves.

## How it is made

`MinimalHeatmap.grid(…)`

- `required List<List<double?>> values`: A list of values per row; null is a cell with no data, passed over.
- `required List<String> rowLabels`: The rows' names, at their start.
- `required List<String> columnLabels`: The columns' names, under the grid.
- `required String semanticLabel`: What a screen reader calls the grid.
- `double? min`: A general heatmap's least value; null, the least value given.
- `double? max`: A general heatmap's greatest value; null, the greatest value given.
- `RawChartValueFormat? valueFormat`: Writes each value with its unit.
- `RawChartFormat? formatValue`: Writes a general heatmap's value in place of `valueFormat`.
- `RawHeatmapCell? highlight`: The app's own cell (now), marked as the picked one is.
- `bool legend = true`: Whether the scale's key stands under the grid.
- `String? semanticSummary`: What a screen reader hears of a general heatmap's data; null, a sentence built from it.
- `String? emptyLabel`: The words a general heatmap with no values shows; null, "No data".
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called when the picked cell changes; null when none is picked.
- `VoidCallback? onShowTable`: Adds "Show data table" for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a tap or a drag does; hoverOnly lets a tap reach a card that holds it.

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
