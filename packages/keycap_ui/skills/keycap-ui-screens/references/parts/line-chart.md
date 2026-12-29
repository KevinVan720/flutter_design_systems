# Line chart: `KeycapLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`KeycapBarChart`](bar-chart.md) for a few separate amounts.
- [`KeycapAreaChart`](area-chart.md) for an amount that adds up.
- [`KeycapSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`KeycapLineChart(…)`

- `required List<String> labels`: The labels along the foot, one per value.
- `required List<KeycapChartSeries> series`: The series.
- `required String semanticLabel`: What it shows, for a screen reader.
- `double height = 200`: Its height, the labels included.
- `String Function(double)? valueText`: How a value reads, with its unit ("4 h", "€12"); plain figures in the reader's digits when null.
- `bool loading = false`: Whether its values are on their way (a spinner in the well).
- `Widget? empty`: What the well says with nothing to show; Keycap's "No results" when null.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`KeycapChartSeries(label, values, …)`

- `String label`: Its name, for the legend and a screen reader.
- `List<double> values`: Its values, one per label of the chart.
- `Color? color`: Its colour; the case's next series colour when null.

Used with it: [`KeycapButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapLineChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [KeycapChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
