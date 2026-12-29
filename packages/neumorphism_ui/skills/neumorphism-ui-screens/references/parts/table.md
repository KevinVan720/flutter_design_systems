# Table: `NeumorphicTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`NeumorphicDataTable`](data-table.md) for rows people sort.
- [`NeumorphicDescriptionList`](description-list.md) for the facts of one item.
- [`NeumorphicListTile`](list-row.md) for items with one or two facts.

## How it is made

`NeumorphicTable(…)`

- `required List<NeumorphicTableColumn> columns`: The column descriptions, in display order.
- `required List<NeumorphicTableRow> rows`: The table records, in display order.
- `String? semanticLabel`: The text identifying this item or control.
- `double stackBelow = 520`: The width below which rows become labelled vertical records.

## Its pieces

`NeumorphicTableColumn(…)`

- `required Widget label`: The text identifying this item or control.
- `bool numeric = false`: Whether to align the column as numeric data.
- `int flex = 1`: The relative width of the column in the wide layout.

`NeumorphicTableRow(cells, …)`

- `List<Object> cells`: Cell content in column order; each entry is text or a widget.
- `VoidCallback? onPressed`: Called when the item is activated.
- `bool selected = false`: Whether this item is selected.
- `String? semanticLabel`: An optional accessible name for the whole row.

Used with it: [`NeumorphicButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicTable(
            columns: const [
              NeumorphicTableColumn(label: Text('Item')),
              NeumorphicTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              NeumorphicTableRow(['Paper', doubleOrder ? '£8' : '£4']),
              NeumorphicTableRow(['Ink', doubleOrder ? '£14' : '£7']),
            ],
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
