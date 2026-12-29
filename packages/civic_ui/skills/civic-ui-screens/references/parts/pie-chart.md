# Pie or donut chart: `CivicPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`CivicBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`CivicMeter`](meter.md) for one part of a whole.

## How it is made

`CivicPieChart(…)`

- `required Widget title`: Names the chart, as its heading and its table’s caption.
- `required List<CivicPieSlice> slices`: Each share’s name and amount.
- `Widget? summary`: What the chart shows, as text, above it.
- `String Function(double)? valueLabel`: A value in words ("€1,240"); null: the reader's numbers.
- `String? labelHeader`: The table's headers ("Kind", "Permits", "Share"); null: none.
- `String? valueHeader`: Names the table’s amount column.
- `String? shareHeader`: Names the table’s percentage column.
- `double size = 200`: The pie's size across, at the reader's text size of 1.
- `FocusNode? focusNode`

## Its pieces

`CivicPieSlice(label, value)`

- `String label`: Its name ("Resident permits").
- `double value`: Its value, 0 or more; its share is its part of all of them.

`CivicSegment<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader says for it where its text says less ("Small" for "S"); null says `label`.

Used with it: [`CivicSegmentedControl`](segmented-control.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'Plan A'),
              CivicSegment(value: true, label: 'Plan B'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicPieChart(
            size: 120,
            title: Text('Budget, ${alternate ? 'Plan B' : 'Plan A'}'),
            slices: [
              CivicPieSlice('Supplies', alternate ? 40 : 50),
              CivicPieSlice('Travel', alternate ? 40 : 30),
              const CivicPieSlice('Fees', 20),
            ],
          ),
        ],
      ),
    ),
  );
}
```
