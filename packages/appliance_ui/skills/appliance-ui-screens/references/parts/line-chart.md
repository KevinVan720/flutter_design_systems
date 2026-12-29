# Line chart: `ApplianceLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ApplianceBarChart`](bar-chart.md) for a few separate amounts.
- [`ApplianceAreaChart`](area-chart.md) for an amount that adds up.
- [`ApplianceSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ApplianceLineChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<ApplianceChartSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `String Function(double)? valueText`: Formats a value in the chart readout.
- `bool loading = false`: Whether its readings are still coming: the ring turns in the window.
- `String? emptyLabel`: What the window says when there are no readings; null reads the reader's word for empty ("Empty").
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ApplianceChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double> values`: Its values, in the labels' order.
- `Color? color`: Its trace's light; null takes the next of the display's.

Used with it: [`ApplianceButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          ApplianceLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
