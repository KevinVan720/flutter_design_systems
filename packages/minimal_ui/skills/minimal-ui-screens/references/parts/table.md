# Table: `MinimalTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`MinimalDataTable`](data-table.md) for rows people sort.
- [`MinimalDescriptionList`](description-list.md) for the facts of one item.
- [`MinimalListTile`](list-row.md) for items with one or two facts.

## How it is made

`MinimalTable(…)`

- `required List<MinimalColumn> columns`: The columns, start to end.
- `required List<MinimalTableRow> rows`: The rows, top to bottom.
- `ValueChanged<int>? onRowPressed`: Receives the row the reader activates.
- `int? sortColumn`: The column the rows are sorted by, for the header's indicator.
- `bool sortAscending = true`: Whether the sorted column runs up.
- `void Function(int, bool)? onSort`: Receives the chosen column and sort direction.
- `Widget? emptyLabel`: The quiet line a table with no rows prints under its header.
- `double? minWidth`: Sets the minimum table width before horizontal scrolling.

`MinimalTable.sliver(…)`: The table as a sliver, for a `CustomScrollView`: its header pins while its rows scroll under it.

## Its pieces

`MinimalCell(text, …)`

- `String text`: What the cell prints.
- `bool strong = false`: Whether it prints in the strong text colour: a row's name.
- `MinimalTone? tone`: Its tone: a status's.

`MinimalCell.badge(…)`: A `MinimalStatusBadge`: the table's status register (`● Ready`). Without `strong`.

`MinimalCell.widget(…)`: Any widget, aligned like the column's text. Also takes `Widget child`. Without `text`, `strong`, `tone`.

`MinimalColumn(label, …)`

- `String label`: The header text; the table upper-cases it.
- `double? width`: A fixed width in logical pixels; null shares the free width by `flex`.
- `int flex = 1`: Its share of the width over what the shared columns' words ask for, when it has no fixed width.
- `bool numeric = false`: Figures: mono, tabular, right-aligned.
- `bool mono = false`: Identifiers: mono in the quiet text colour, aligned at the start.
- `bool sortable = false`: Whether its header sorts the table.
- `bool? alignEnd`: Right-align the column's header and cells; null aligns `numeric` columns at the end and everything else at the start.

`MinimalTableRow(cells, …)`

- `List<MinimalCell> cells`: Its cells, one per column.
- `bool faded = false`: Whether it prints faint: archived, past.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Opens the row; null leaves it still.
- `String? semanticLabel`: What a screen reader announces for the row; null reads its cells.

Used with it: [`MinimalButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalTable(
            columns: const [
              MinimalColumn('Item'),
              MinimalColumn('Cost', numeric: true),
            ],
            rows: [
              MinimalTableRow([
                const MinimalCell('Paper'),
                MinimalCell(doubleOrder ? '£8' : '£4'),
              ]),
              MinimalTableRow([
                const MinimalCell('Ink'),
                MinimalCell(doubleOrder ? '£14' : '£7'),
              ]),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```
