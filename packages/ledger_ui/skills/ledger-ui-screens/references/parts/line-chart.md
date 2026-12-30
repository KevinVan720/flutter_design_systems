# Line chart: `LedgerMonthLine`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`LedgerMonthBars`](bar-chart.md) for a few separate amounts.
- [`LedgerCumulativeChart`](area-chart.md) for an amount that adds up.
- [`LedgerSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`LedgerMonthLine(…)`

- `required List<double> values`: Closing balance on each recorded day.
- `required double start`: Opening balance on day zero.
- `required int days`: Number of days in the month.
- `required double low`: Lower bound of the vertical scale.
- `required double high`: Upper bound of the vertical scale.
- `required List<LedgerGridLine> grid`: Values and labels for the horizontal rules.
- `Widget? endLabel`: The text beside today's point.
- `List<LedgerChartMark> marks = const []`: Marks at days, such as a payday.
- `bool endAbove = false`: Whether the text of today is above its point.
- `required DateTime month`: The month it shows; the day is not used.
- `double? height`: Sets the plot height.
- `double? deskHeight`: The height from 1024 wide; null follows the width.
- `String? semanticLabel`: Spoken summary of the series.
- `bool showTableToggle = false`: Whether there is a button below the chart that opens its values as a table.
- `String? labelHeader`: The heading of the first column of that table, such as "Month"; null shows none.

## Its pieces

`LedgerChartMark(day, text, …)`

- `int day`: The day of the month; in `LedgerMonthBars`, the index of a bar.
- `String text`: The text.
- `bool below = false`: Whether the text is below the point.

`LedgerGridLine(value, label)`

- `double value`: The value at which the line is.
- `String label`: The text at the end of the line.

Used with it: [`LedgerButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerMonthLine(
            values: balances,
            start: balances.first,
            days: alternate ? 28 : 31,
            low: 80,
            high: 120,
            grid: const [LedgerGridLine(90, '90'), LedgerGridLine(110, '110')],
            month: DateTime(2025, alternate ? 2 : 1),
            semanticLabel:
                '$period daily balance: ${balances.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
