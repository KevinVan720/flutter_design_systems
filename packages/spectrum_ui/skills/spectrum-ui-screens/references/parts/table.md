# Table: `SpectrumTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`SpectrumDataTable`](data-table.md) for rows people sort.
- [`SpectrumLabeledValue`](description-list.md) for the facts of one item.
- [`SpectrumListTile`](list-row.md) for items with one or two facts.

## How it is made

`SpectrumTable(…)`

- `required List<SpectrumTableColumn> columns`: The columns. Each `SpectrumTableColumn` has a label.
- `required List<List<Widget>> rows`: The rows, with one widget for each column.
- `SpectrumTableDensity density = SpectrumTableDensity.regular`: How much room the rows have.
- `bool quiet = false`: Whether there is no frame round the table.
- `String? semanticLabel`: The name of the table, for a screen reader.

## Its pieces

`SpectrumTableColumn(…)`

- `required Widget label`: Its name.
- `bool numeric = false`: Whether it holds numbers: they stand at its end, one under another.
- `double flex = 1`: Its share of the room that is left over.

`SpectrumTableDensity`: `compact`, `regular`, `spacious`

Used with it: [`SpectrumButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpectrumTable(
            semanticLabel: 'Costs',
            columns: const [
              SpectrumTableColumn(label: Text('Item')),
              SpectrumTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: SpectrumButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
