# Heatmap: `PixelHeatmap`

A heatmap shows amounts as colours in a grid of rows and columns.

**Use it** for a pattern across two scales, such as the hours of each weekday.

**Use instead:**

- [`PixelBarChart`](bar-chart.md) for comparing a few amounts exactly.
- [`PixelTable`](table.md) for the figures themselves.

## How it is made

`PixelHeatmap(…)`

- `required List<List<double?>> values`: A list of values per row; null is a cell with no data, passed over.
- `required List<String> rowLabels`: The rows' names, at their start.
- `required List<String> columnLabels`: The columns' names, under the grid.
- `required String semanticLabel`: What a screen reader calls the grid.
- `double? min`: The value of the palest shade; the least value when null.
- `double? max`: The value of the deepest shade; the greatest when null.
- `int cell = 9`: A cell's side, in art pixels.
- `PixelRamp? ramp`: Its colour; the fill's when null.
- `PixelChartValueFormat? valueFormat`: Writes each value with its unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `bool showLegend = true`: Whether the scale's key stands under the cells: its steps, with the least and the greatest value at their ends.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelRamp(…)`

- `required Color light`: The lit step: a bevel's top and start, a hover.
- `required Color face`: The material's own colour.
- `required Color shade`: The shaded step: a bevel's bottom and end, a press.
- `required Color band`: The front a key stands on, darker than the shade.
- `required Color edge`: The outline.
- `required Color onFace`: Words and glyphs on the face.

`PixelRamp.shaded(…)`: A hue-shifted ramp from `face`: the light warms toward yellow, the shade and band cool toward blue, as pixel artists shade. Also takes `double spread = 1`. Without `light`, `shade`, `band`.

## Read a week of activity

Commits per two hours, Monday to Friday. Point at a cell, or tap it, to read its value. Friday at 5 PM has no data and is skipped.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: const PixelHeatmap(
      semanticLabel: 'Commits',
      cell: 14,
      values: _commits,
      rowLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      columnLabels: ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM', '7 PM'],
    ),
  );
}
```
