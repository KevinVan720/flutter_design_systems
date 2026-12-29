# Data table: `BrutalDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`BrutalTable`](table.md) for figures people only read.
- [`BrutalListTile`](list-row.md) for items people open one by one.

## How it is made

`BrutalDataTable<R>(…)`

- `required BrutalTableController<R> controller`: The rows, the columns and the view of them.
- `required String Function(R, String) cell`: Supplies the display value for a row and column.
- `Widget Function(BuildContext, R, String)? cellBuilder`: A cell as a widget, over `cell`'s words: a chip, a glyph, a figure in a surface of its own.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `bool selectable = true`: Whether a press and Space select rows.
- `ValueChanged<R>? onActivate`: A row's Enter, or its press when the table does not select.
- `String? emptyText`: What it says when no row matches.

## Its pieces

`BrutalDataColumn<R>(…)`

- `required String id`: The key that names it to the controller's sorting (`RawDataTableController.sortBy`, `RawDataTableController.sortColumn`).
- `required String label`: Its heading.
- `Comparable<Object?> Function(R)? sortKey`: What a row sorts by in this column; null: it does not sort.
- `bool numeric = false`: Whether it holds numbers (the design system aligns them to the end).
- `int flex = 1`: Its share of the table's width.

`BrutalTableController<R>(…)`

- `required List<R> rows`
- `required List<BrutalDataColumn<R>> columns`: The columns, in order.
- `Object Function(R)? rowKey`
- `int? pageSize`
- `bool Function(R, String)? filter`: Whether `query` keeps a row; null: every row is kept.

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = BrutalTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      BrutalDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      BrutalDataColumn(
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
      child: BrutalDataTable<(String, int)>(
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
import 'package:brutal_ui/brutal_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = BrutalTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      BrutalDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      BrutalDataColumn(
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
      child: BrutalDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cell: cell,
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
