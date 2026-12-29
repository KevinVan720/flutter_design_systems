# Data table: `HologramDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`HologramTable`](table.md) for figures people only read.
- [`HologramListRow`](list-row.md) for items people open one by one.

## How it is made

`HologramDataTable<R>(…)`

- `required HologramDataTableController<R> controller`: The model, a `HologramDataTableController`: rows, columns, sort, filter, page and selection. The caller makes it, keeps it and disposes it.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds the cell for a row and a column.
- `bool selectable = false`: Whether a press and Space select rows, each with a tick at its start.
- `ValueChanged<R>? onActivate`: Called with a row on its Enter, or on its press when the table does not select.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `String Function(RawSortDirection)? sortedHint`: What a screen reader hears after a sorted header's name.

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  // Two rows a page: the table sets its page keys under the rows.
  final stock = HologramDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      HologramDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      HologramDataColumn(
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
      child: HologramDataTable<(String, int)>(
        controller: stock,
        cellBuilder: (context, item, column) =>
            Text(column.id == 'item' ? item.$1 : '${item.$2}'),
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = HologramDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      HologramDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      HologramDataColumn(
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
      child: HologramDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
