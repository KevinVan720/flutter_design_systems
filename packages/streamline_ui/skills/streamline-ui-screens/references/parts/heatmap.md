# Heatmap: `StreamlineHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`StreamlineBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`StreamlineTable`](table.md) for the figures themselves.

## How it is made

`StreamlineHeatmap(…)`

- `required List<List<double?>> values`: The values, by row, then column; null where one is missing.
- `required List<String> rowLabels`: The rows' names.
- `required List<String> columnLabels`: The columns' names; where they stand too close, every other is printed, or every third.
- `required String semanticLabel`: What a screen reader calls the chart.
- `double? min`: The value of the palest glass; the least of `values` when null.
- `double? max`: The value of the strongest glass; the greatest of `values` when null.
- `String Function(double)? formatValue`: Writes a value.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; one from the data when null.
- `ValueChanged<StreamlineHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or null.
- `String? emptyLabel`: The words on a card with no values; the reader's words for "No results" when null.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: const StreamlineHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
