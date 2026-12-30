# Heatmap: `WeHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`WeBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`WeTable`](table.md) for the figures themselves.

## How it is made

`WeHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null for a missing one.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The value with the lightest colour; the lowest one when null.
- `double? max`: The value with the strongest colour; the highest one when null.
- `double cellHeight = 28`: The height of a row.
- `WeChartValueFormat? valueFormat`: How a value is written; as a plain number when null.
- `WeHeatmapCell? highlighted`: The cell with a border while none is picked, such as the current hour.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: Which gestures pick a cell.
- `ValueChanged<WeHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, and with null when none is picked.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: const WeHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
