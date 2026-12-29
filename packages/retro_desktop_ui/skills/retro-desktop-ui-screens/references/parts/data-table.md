# Data table: `RetroDesktopDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`RetroDesktopTable`](table.md) for figures people only read.
- [`RetroDesktopListTile`](list-row.md) for items people open one by one.

## How it is made

`RetroDesktopDataTable<R>(…)`

- `required RawDataTableController<R> controller`: Holds the rows, columns, sorting, selection and current page.
- `required String Function(R, RawDataColumn<R>) cellText`: A cell's text.
- `Widget Function(BuildContext, R, RawDataColumn<R>)? cellBuilder`: A cell as a widget, drawn in the cell in `cellText`'s place (a `Text` one line, cut with an ellipsis, as its text is); `cellText` stays what sorting and a screen reader read.
- `bool selectable = true`: Whether rows can be chosen with boxes.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `ValueChanged<R>? onActivate`: Called when a row is opened (Enter, or a double press).
- `String? selectLabel`: Names an individual row’s selection control.
- `String? selectAllLabel`: The boxes' names for a screen reader.

Used with it: [`RetroDesktopSurface`](page.md).

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});
  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = RawDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    pageSize: 2,
    rowKey: (item) => item.$1,
    columns: [
      RawDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      RawDataColumn(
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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopDataTable<(String, int)>(
          controller: stock,
          cellText: (item, column) =>
              column.id == 'item' ? item.$1 : '${item.$2}',
        ),
      ),
    ),
  );
}
```

## Open a row

Use the arrow at the start of a row to see what was ordered. Sort by Total: an open row stays open.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = RawDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      RawDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
      RawDataColumn(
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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopDataTable<(String, int, String)>(
          controller: orders,
          selectable: false,
          cellText: (order, column) => cell(order, column.id),
          detailBuilder: (context, order) => Text(order.$3),
        ),
      ),
    ),
  );
}
```
