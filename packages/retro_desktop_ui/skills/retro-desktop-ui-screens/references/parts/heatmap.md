# Heatmap: `RetroDesktopHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`RetroDesktopBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`RetroDesktopTable`](table.md) for the figures themselves.

## How it is made

`RetroDesktopHeatmap(…)`

- `required List<List<double?>> values`: The values, one list for each row; null for an empty cell.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns; where they don't all fit, some are left out.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The least value of the scale; null takes that of `values`.
- `double? max`: The greatest value of the scale; null takes that of `values`.
- `RawChartValueFormat? valueFormat`: How a value is written, such as with a unit; null writes the number.
- `RawChartFormat? formatValue`: Writes a value, in place of `valueFormat`.
- `RawHeatmapCell? highlight`: A cell that is marked, such as today.
- `bool legend = true`: Whether the scale is shown below the grid.
- `String? semanticSummary`: What a screen reader reads about the values; null takes a sentence made from them.
- `String? emptyLabel`: The text shown without any values; null takes one in the app's language.
- `ValueChanged<RawHeatmapCell?>? onActiveCellChanged`: Called when another cell is chosen; null when none is.
- `VoidCallback? onShowTable`: Called when somebody with a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a press does: choose a cell, or leave the press to what the grid is in.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: const ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
