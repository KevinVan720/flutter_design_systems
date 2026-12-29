# Data table: `MinimalDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`MinimalTable`](table.md) for figures people only read.
- [`MinimalListTile`](list-row.md) for items people open one by one.

## How it is made

`MinimalDataTable<R>(…)`

- `required List<R> rows`: Every row, unsorted.
- `required List<MinimalDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`: Tells rows apart when rows is replaced (the row itself unstated).
- `int? pageSize`: Limits the number of rows on each page.
- `String query = ''`: Supplies the text used to filter rows.
- `bool Function(R, String)? filter`: Decides whether a row matches the current query.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<List<R>>? onSelectionChanged`: Called with the selected rows as the selection changes.
- `ValueChanged<R>? onRowActivated`: A row's Enter, or its press when the table does not select.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.

## Its pieces

`MinimalDataColumn<R>(label, …)`

- `String label`: Its heading, printed in capitals.
- `required String Function(R) value`: The text a row shows in it.
- `Comparable<Object?> Function(R)? sortKey`: What a row sorts by; null with `sortable` sorts by `value`.
- `bool sortable = false`: Whether a press on its header sorts it (always, with a `sortKey`).
- `bool numeric = false`: Figures: right-aligned, in mono.
- `bool mono = false`: Its values in mono (an id, a code).
- `int flex = 1`: Its share of the width the figure and id columns leave, over what the shared columns' words ask for; `numeric` and `mono` columns take their own width instead.
- `Widget Function(BuildContext, R)? cellBuilder`: Paints a row's cell in place of `value`'s words (a status badge).

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SortStock extends StatelessWidget {
  const SortStock({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: MinimalDataTable<(String, int)>(
        rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
        rowKey: (item) => item.$1,
        pageSize: 2,
        columns: [
          MinimalDataColumn('Item', value: (item) => item.$1, sortable: true),
          MinimalDataColumn(
            'Units',
            value: (item) => '${item.$2}',
            sortKey: (item) => item.$2,
            numeric: true,
          ),
        ],
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class OpenOrder extends StatelessWidget {
  const OpenOrder({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: MinimalDataTable<(String, int, String)>(
        rows: const [
          ('A-104', 48, 'Two field guides and a tote bag'),
          ('A-105', 12, 'One set of postcards'),
          ('A-106', 30, 'Three notebooks'),
        ],
        rowKey: (order) => order.$1,
        selectable: false,
        columns: [
          MinimalDataColumn(
            'Order',
            value: (order) => order.$1,
            sortable: true,
          ),
          MinimalDataColumn(
            'Total',
            value: (order) => '\$${order.$2}',
            sortKey: (order) => order.$2,
            numeric: true,
          ),
        ],
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
