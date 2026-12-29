# Data table: `StreamlineDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`StreamlineTable`](table.md) for figures people only read.
- [`StreamlineListTile`](list-row.md) for items people open one by one.

## How it is made

`StreamlineDataTable<R>(…)`

- `required StreamlineDataTableController<R> controller`: The rows, columns, sorting, page and choice: a `StreamlineDataTableController`.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: A cell's content.
- `bool selectable = true`: Whether rows can be chosen; a chosen row stays pressed in with its latch lit.
- `ValueChanged<R>? onActivate`: Called when a row is opened (Enter, or a double tap).
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `int Function(RawDataColumn<R>)? flexOf`: A column's share of the width; 1 when null.
- `String? selectAllLabel`: What a screen reader calls the latch that chooses the page.
- `String? emptyLabel`: What shows when there are no rows.

Used with it: [`StreamlinePagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = StreamlineDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      StreamlineDataColumn(
        id: 'item',
        label: 'Item',
        sortKey: (item) => item.$1,
      ),
      StreamlineDataColumn(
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamlineDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => StreamlinePagination(
              page: stock.page,
              count: stock.pageCount,
              onChanged: stock.goToPage,
            ),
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
import 'package:streamline_ui/streamline_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = StreamlineDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      StreamlineDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      StreamlineDataColumn(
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
      child: StreamlineDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
