# Heatmap: `SpectrumHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`SpectrumBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`SpectrumTable`](table.md) for the figures themselves.

## How it is made

`SpectrumHeatmap(…)`

- `required List<List<double?>> values`: The values, a list for each row; null for a missing one.
- `required List<String> rowLabels`: The names of the rows.
- `required List<String> columnLabels`: The names of the columns.
- `required String semanticLabel`: The name for a screen reader.
- `double? min`: The value of the weakest colour; the lowest value when null.
- `double? max`: The value of the strongest colour; the highest value when null.
- `double cellHeight = 28`: The height of a row, at least that of its name.
- `SpectrumChartValueFormat? valueFormat`: How a value is written; as a plain number when null.
- `SpectrumHeatmapCell? highlighted`: The cell with a ring while none is picked, such as the one of today.
- `bool showLegend = true`: Whether the colours are explained under the chart.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `SpectrumChartInteraction interaction = SpectrumChartInteraction.tapAndDrag`: Which gestures pick a cell.
- `ValueChanged<SpectrumHeatmapCell?>? onActiveCellChanged`: Called with the picked cell, and with null when none is picked.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
    child: const SpectrumHeatmap(
      semanticLabel: 'Commits',
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
