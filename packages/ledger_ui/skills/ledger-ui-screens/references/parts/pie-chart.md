# Pie or donut chart: `LedgerPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`LedgerMonthBars`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`LedgerGauge`](meter.md) for one part of a whole.

## How it is made

`LedgerPieChart(…)`

- `required Widget label`: Names the budget and plan.
- `required List<LedgerShare> shares`: Names each category and its share of the total.
- `String Function(double)? format`: How an amount prints; null: the plain number in the reader's digits ("1,150").
- `Widget? totalLabel`: The word under the whole, in the small capitals; null: Total in English, and in another language none (the whole stands alone; pass the app's word, 'الإجمالي', 'Gesamt').
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`LedgerShare(label, value)`

- `String label`: Its text.
- `double value`: Its amount.

Used with it: [`LedgerButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';

  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 12),
          LedgerPieChart(
            shares: [
              LedgerShare('Supplies', amounts[0]),
              LedgerShare('Travel', amounts[1]),
              LedgerShare('Fees', amounts[2]),
            ],
            label: Text('$period budget by category'),
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
