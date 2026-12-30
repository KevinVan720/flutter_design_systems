# Scatter chart: `LedgerScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`LedgerMonthLine`](line-chart.md) for one value over time.
- [`LedgerMonthBars`](bar-chart.md) for one value of each item.

## How it is made

`LedgerScatterChart(…)`

- `required List<RawChartSeries> series`: The points.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 220`: The height, without the names of the series below it.
- `RawChartFormat? formatX`: Writes a value of the horizontal axis; null writes only the number.
- `RawChartFormat? formatY`: Writes a value of the vertical axis, in place of `valueFormat`.
- `RawChartValueFormat? valueFormat`: How the values of the vertical axis are written, such as with a unit; null writes only the number.
- `String? semanticSummary`: What a screen reader says of the values; null puts it together from them.
- `String? emptyLabel`: The text when there are no points; null shows one in the app's language.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Whether a tap and a drag pick a point, or go to what is around the chart.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:ledger_ui/ledger_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(1, 3.2),
      RawChartPoint(2, 4.1),
      RawChartPoint(4, 4.6),
      RawChartPoint(6, 5.0),
      RawChartPoint(9, 4.4),
      RawChartPoint(12, 3.9),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [
      RawChartPoint(1, 9),
      RawChartPoint(3, 22),
      RawChartPoint(5, 28),
      RawChartPoint(7, 25),
      RawChartPoint(10, 30),
      RawChartPoint(13, 18),
    ],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: LedgerScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
