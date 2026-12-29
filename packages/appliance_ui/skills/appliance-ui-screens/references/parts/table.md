# Table: `ApplianceTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ApplianceDataTable`](data-table.md) for rows people sort.
- [`ApplianceDescriptionList`](description-list.md) for the facts of one item.
- [`ApplianceListTile`](list-row.md) for items with one or two facts.

## How it is made

`ApplianceTable(…)`

- `required List<ApplianceTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The rows, a text for each column.
- `Widget Function(BuildContext, int, int)? cellBuilder`: What the cell at `rows`' `row` and `columns`' `column` holds (a badge, a lamp, words in two weights), laid out as given in the cell's padding and print; null: the row's text.

## Its pieces

`ApplianceTableColumn(label, …)`

- `Widget label`: Its heading: a `Text` printed as a legend, in capitals, or any widget as given.
- `bool numeric = false`: Whether it holds figures: set to the end, in even widths.
- `int flex = 1`: Its share of the width.

Used with it: [`ApplianceButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceTable(
            columns: const [
              ApplianceTableColumn(Text('Item')),
              ApplianceTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
