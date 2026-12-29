# Data table: `WeDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`WeTable`](table.md) for figures people only read.
- [`WeListTile`](list-row.md) for items people open one by one.

## How it is made

`WeDataTable<R>(…)`

- `required WeDataTableController<R> controller`: The rows, the columns and the table's view of them.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: What stands in a cell.
- `bool selectable = true`: Whether rows can be chosen, with a box before each.
- `ValueChanged<R>? onActivate`: Called with a row that is opened: by Enter, or a double tap.
- `Widget? Function(BuildContext, R)? detailBuilder`: What is inside a row; null for a row with nothing inside. The arrow at the row's start, or the right and left arrow keys, open it below the row. The `controller` knows which rows are open.
- `int Function(RawDataColumn<R>)? flexOf`: A column's share of the width; 1 for each when null.
- `String? selectAllLabel`: What a screen reader calls the box that chooses the page's rows; the localized "Select all" when null.

Used with it: [`WeListGroup`](grouped-list.md), [`WePagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = WeDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      WeDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      WeDataColumn(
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
          WeListGroup(
            children: [
              WeDataTable<(String, int)>(
                controller: stock,
                cellBuilder: (context, item, column) =>
                    Text(column.id == 'item' ? item.$1 : '${item.$2}'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => WePagination(
              page: stock.page,
              pageCount: stock.pageCount,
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
import 'package:we_design_ui/we_design_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = WeDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      WeDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      WeDataColumn(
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
      child: WeListGroup(
        children: [
          WeDataTable<(String, int, String)>(
            controller: orders,
            selectable: false,
            cellBuilder: (context, order, column) =>
                Text(cell(order, column.id)),
            detailBuilder: (context, order) => Text(order.$3),
          ),
        ],
      ),
    ),
  );
}
```
