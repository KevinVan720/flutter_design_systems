# Table: `ExpressiveTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`ExpressiveDataTable`](data-table.md) for rows people sort.
- [`ExpressiveDescriptionList`](description-list.md) for the facts of one item.
- [`ExpressiveListTile`](list-row.md) for items with one or two facts.

## How it is made

`ExpressiveTable(…)`

- `required List<ExpressiveTableColumn> columns`: The columns, in order.
- `required List<ExpressiveTableRow> rows`: The rows, in order.
- `String? semanticLabel`: What the table is, read out before it.
- `RawWindowSizeClass stackBelow = RawWindowSizeClass.medium`: Sets the width class below which a row becomes a stack of labelled values.

## Its pieces

`ExpressiveTableColumn(label, …)`

- `Widget label`: The column's head.
- `bool numeric = false`: Figures: set to the column's end in tabular numerals, so they line up.
- `int flex = 1`: Its share of the width, beside the other columns' shares.

`ExpressiveTableRow(cells, …)`

- `List<Object> cells`: The cells, in column order: each a `String` or a `Widget`.
- `VoidCallback? onPressed`: Called when the row is pressed: the whole row opens something.
- `bool selected = false`: Chosen: the row wears the list's selected container.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveTable(
            columns: const [
              ExpressiveTableColumn(Text('Item')),
              ExpressiveTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              ExpressiveTableRow(['Paper', doubleOrder ? '£8' : '£4']),
              ExpressiveTableRow(['Ink', doubleOrder ? '£14' : '£7']),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
