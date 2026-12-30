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
- `PixelRamp? ramp`: The colours; the theme's main colour when null.
- `PixelChartValueFormat? valueFormat`: Writes each value with its unit.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `bool showLegend = true`: Whether the colours are explained under the chart.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelRamp(…)`

- `required Color light`: The light edges at the top and the start.
- `required Color face`: The surface.
- `required Color shade`: The dark edges at the bottom and the end, and the surface when pressed.
- `required Color band`: The front of a raised button, below its surface.
- `required Color edge`: The outline.
- `required Color onFace`: The text and icons on the surface.

`PixelRamp.shaded(…)`: Colours made from `face`. Also takes `double spread = 1`. Without `light`, `shade`, `band`.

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
