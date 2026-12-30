# Heatmap: `StreamlineHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`StreamlineBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`StreamlineTable`](table.md) for the figures themselves.

## How it is made

`StreamlineHeatmap(…)`

- `required List<List<double?>> values`: The values, by row and then by column; null where one is missing.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The value of the faintest step; null uses the least of `values`.
- `double? max`: The value of the strongest step; null uses the largest of `values`.
- `String Function(double)? formatValue`: Writes a value.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<StreamlineHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, or with null when none is picked any more.
- `String? emptyLabel`: The text in a heatmap without values; null says "No results" in the user's language.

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
