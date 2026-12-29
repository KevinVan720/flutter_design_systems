# Data table: `GlossDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`GlossTable`](table.md) for figures people only read.
- [`GlossListTile`](list-row.md) for items people open one by one.

## How it is made

`GlossDataTable<R>(…)`

- `required GlossTableController<R> controller`: Its rows, columns and state.
- `String Function(R, String)? cell`: A cell's text.
- `Widget Function(BuildContext, R, String)? cellBuilder`: Builds a custom cell, over its text formatter.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `bool selectable = true`: Whether rows can be chosen.
- `ValueChanged<R>? onActivate`: A row opened (Enter, a double press).
- `String? emptyText`: Sets the message shown when there are no matching rows.

## Its pieces

`GlossDataColumn<R>(…)`

- `required String id`: The key that names it to the controller's sorting (`RawDataTableController.sortBy`, `RawDataTableController.sortColumn`).
- `required String label`: Its heading.
- `Widget? labelWidget`: What the design system paints in place of `label`; null: `label`.
- `Comparable<Object?> Function(R)? sortKey`: What a row sorts by in this column; null: it does not sort.
- `bool numeric = false`: Whether it holds numbers (the design system aligns them to the end).
- `int flex = 1`: Its share of the width.

`GlossTableController<R>(…)`

- `required List<R> rows`
- `required List<GlossDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`
- `int? pageSize`
- `bool Function(R, String)? filter`: Whether `query` keeps a row; null: every row is kept.

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = GlossTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      GlossDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      GlossDataColumn(
        id: 'units',
        label: 'Units',
        numeric: true,
        sortKey: (item) => item.$2,
      ),
    ],
  );
  @override
  void dispose() {
    stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: GlossDataTable<(String, int)>(
        controller: stock,
        cell: (item, column) => column == 'item' ? item.$1 : '${item.$2}',
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = GlossTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      GlossDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      GlossDataColumn(
        id: 'total',
        label: 'Total',
        numeric: true,
        sortKey: (order) => order.$2,
      ),
    ],
  );

  String cell((String, int, String) order, String column) =>
      column == 'order' ? order.$1 : '\$${order.$2}';

  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 620),
    child: SingleChildScrollView(
      child: GlossDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
