# Table: `ClayTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ClayDataTable`](data-table.md) for rows people sort.
- [`ClayDescriptionList`](description-list.md) for the facts of one item.
- [`ClayListTile`](list-row.md) for items with one or two facts.

## How it is made

`ClayTable(…)`

- `required List<ClayTableColumn> columns`: The columns.
- `required List<List<String>> rows`: The rows, a cell's text per column.
- `Widget? Function(BuildContext, int, int)? cellBuilder`: A body cell as a widget, by its row and column (0 first), over its text in `rows`; null keeps the text.
- `double minColumnWidth = 96`: The narrowest a column may be before the table scrolls.

## Its pieces

`ClayTableColumn(label, …)`

- `String label`: Its heading.
- `bool numeric = false`: Whether it holds figures: they stand at its end, in even widths.
- `int flex = 1`: Its share of the width.

Used with it: [`ClayButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayTable(
            columns: const [
              ClayTableColumn('Item'),
              ClayTableColumn('Cost', numeric: true),
            ],
            rows: [
              ['Paper', doubleOrder ? '£8' : '£4'],
              ['Ink', doubleOrder ? '£14' : '£7'],
            ],
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
