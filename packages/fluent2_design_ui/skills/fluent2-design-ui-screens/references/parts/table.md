# Table: `Fluent2Table`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`Fluent2DataGrid`](data-table.md) for rows people sort.
- [`Fluent2DescriptionList`](description-list.md) for the facts of one item.
- [`Fluent2ListItem`](list-row.md) for items with one or two facts.

## How it is made

`Fluent2Table(…)`

- `required List<Fluent2TableColumn> columns`: The columns, in order.
- `required List<Fluent2TableRow> rows`: The rows, in order.
- `int? sortColumn`: The sorted column's index.
- `Fluent2SortDirection sortDirection = Fluent2SortDirection.ascending`: Which way the sorted column runs.
- `ValueChanged<int>? onSort`: Asked to sort by the column pressed.
- `Set<int>? selected`: Indicates whether the item is selected.
- `ValueChanged<Set<int>>? onSelectionChanged`: Receives the updated row selection.
- `Fluent2TableSize size = Fluent2TableSize.medium`: Selects the size of the component.
- `Fluent2TableSelectionAppearance selectionAppearance = Fluent2TableSelectionAppearance.neutral`: The fill a selected row wears.
- `String? semanticLabel`: What a screen reader calls the table.

## Its pieces

`Fluent2SortDirection`: `ascending`, `descending`

`Fluent2TableCell(text, …)`

- `String text`: The cell's words.
- `Widget? child`: `text` as a widget of the app's own, drawn in its place; `text` still names it (for a screen reader, search and type-ahead).
- `String? description`: A quieter line under `text`; null shows none.
- `Widget? media`: What leads the cell (an icon, an avatar); null shows nothing.
- `bool primary = false`: Whether this is the row's main cell, its text in the stronger weight.

`Fluent2TableColumn(label, …)`

- `String label`: The header's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `double? width`: A fixed width; null takes a `flex` share.
- `int flex = 1`: The column's share of the space left when it has no fixed width.
- `double minWidth = 96`: The narrowest the column stands.
- `bool numeric = false`: Whether it holds figures, set at the end in tabular digits.
- `bool sortable = false`: Whether its header sorts the table.

`Fluent2TableRow(…)`

- `required List<Fluent2TableCell> cells`: The row's cells, one per column.
- `VoidCallback? onPressed`: Called when the row is pressed; null makes it still.
- `String? semanticLabel`: What a screen reader says for the row; null says its cells.

`Fluent2TableSelectionAppearance`: `neutral`, `brand`

`Fluent2TableSize`: `extraSmall`, `small`, `medium`

Used with it: [`Fluent2Button`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2Table(
            columns: const [
              Fluent2TableColumn('Item', minWidth: 72),
              Fluent2TableColumn('Cost', minWidth: 60, numeric: true),
            ],
            rows: [
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Paper'),
                  Fluent2TableCell(doubleOrder ? '£8' : '£4'),
                ],
              ),
              Fluent2TableRow(
                cells: [
                  const Fluent2TableCell('Ink'),
                  Fluent2TableCell(doubleOrder ? '£14' : '£7'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
