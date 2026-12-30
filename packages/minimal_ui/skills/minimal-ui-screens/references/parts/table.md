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

`MinimalTable.sliver(…)`: A table for a `CustomScrollView`, whose header stays at the top while its rows scroll.

## Its pieces

`MinimalCell(text, …)`

- `String text`: The text.
- `bool strong = false`: Whether the text stands out, for the name of the row.
- `MinimalTone? tone`: What the value means, which gives it its colour.

`MinimalCell.badge(…)`: A `MinimalStatusBadge` labelled `text`. Without `strong`.

`MinimalCell.widget(…)`: Any widget. Also takes `Widget child`. Without `text`, `strong`, `tone`.

`MinimalColumn(label, …)`

- `String label`: Its label, shown in capitals.
- `double? width`: Its width.
- `int flex = 1`: Its share of the width that is left over, without a `width`.
- `bool numeric = false`: Whether it holds numbers: in Geist Mono, at the end.
- `bool mono = false`: Whether it holds ids or codes: in Geist Mono, in grey.
- `bool sortable = false`: Whether pressing its label calls `MinimalTable.onSort`.
- `bool? alignEnd`: Whether its cells stand at the end.

`MinimalTableRow(cells, …)`

- `List<MinimalCell> cells`: The cells, one for each column.
- `bool faded = false`: Whether it is paler, for something that is done or closed.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onPressed`: Called when pressed; null calls `MinimalTable.onRowPressed`.
- `String? semanticLabel`: What a screen reader reads for the row; null reads its cells.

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
