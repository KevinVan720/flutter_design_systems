# Heatmap: `HologramHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`HologramBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`HologramTable`](table.md) for the figures themselves.

## How it is made

`HologramHeatmap(…)`

- `required List<List<double?>> values`: The values, row by row; null, no value.
- `required List<String> rowLabels`: The rows' names.
- `required List<String> columnLabels`: The columns' names.
- `required String semanticLabel`: What it shows, said first by a screen reader.
- `double? min`: The value drawn as the empty track; the least value when null.
- `double? max`: The value drawn in the full light; the greatest when null.
- `double cell = 22`: A cell's side, its gap included; smaller when the room is narrower.
- `Color? color`: Its light; the theme's when null.
- `HologramChartValueFormat? valueFormat`: How its values are written, with their unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: What touches and clicks do.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadActivity extends StatelessWidget {
  const ReadActivity({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const HologramHeatmap(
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
