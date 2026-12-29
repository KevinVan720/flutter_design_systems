# Data table: `SpectrumDataTable`

A data table is a table whose rows people can sort.

**Use it** for records people work with, such as stock or invoices.

**Use instead:**

- [`SpectrumTable`](table.md) for figures people only read.
- [`SpectrumListTile`](list-row.md) for items people open one by one.

## How it is made

`SpectrumDataTable<R>(…)`

- `required SpectrumDataTableController<R> controller`: Holds the rows, the columns, the sorting, the current page and the selection.
- `required Widget Function(BuildContext, R, RawDataColumn<R>) cellBuilder`: Builds the content of a cell.
- `bool selectable = true`: Whether rows can be selected.
- `ValueChanged<R>? onActivate`: Called when a row is opened with Enter or a double tap.
- `Widget? Function(BuildContext, R)? detailBuilder`: Builds what opens below a row.
- `int Function(RawDataColumn<R>)? flexOf`: The share of the width a column gets. By default 1.
- `SpectrumTableDensity density = SpectrumTableDensity.regular`: How high the rows are.
- `bool quiet = false`: Whether it has no edge round it.
- `String? selectAllLabel`: The name of the box that selects the whole page, for a screen reader.

## Its pieces

`SpectrumTableDensity`: `compact`, `regular`, `spacious`

Used with it: [`SpectrumPagination`](pagination.md).

## Sort the stock list

Sort by Units to put the smallest quantity first, then reverse the order. Select a row or move to the next page to inspect the remaining record.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SortStock extends StatefulWidget {
  const SortStock({super.key});

  @override
  State<SortStock> createState() => _SortStockState();
}

class _SortStockState extends State<SortStock> {
  final stock = SpectrumDataTableController<(String, int)>(
    rows: const [('Ink', 12), ('Paper', 4), ('Pens', 8)],
    rowKey: (item) => item.$1,
    pageSize: 2,
    columns: [
      SpectrumDataColumn(id: 'item', label: 'Item', sortKey: (item) => item.$1),
      SpectrumDataColumn(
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
          SpectrumDataTable<(String, int)>(
            controller: stock,
            cellBuilder: (context, item, column) =>
                Text(column.id == 'item' ? item.$1 : '${item.$2}'),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: stock,
            builder: (context, _) => SpectrumPagination(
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
import 'package:spectrum_ui/spectrum_ui.dart';

class OpenOrder extends StatefulWidget {
  const OpenOrder({super.key});
  @override
  State<OpenOrder> createState() => _OpenOrderState();
}

class _OpenOrderState extends State<OpenOrder> {
  final orders = SpectrumDataTableController<(String, int, String)>(
    rows: const [
      ('A-104', 48, 'Two field guides and a tote bag'),
      ('A-105', 12, 'One set of postcards'),
      ('A-106', 30, 'Three notebooks'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      SpectrumDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
      SpectrumDataColumn(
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
      child: SpectrumDataTable<(String, int, String)>(
        controller: orders,
        selectable: false,
        cellBuilder: (context, order, column) => Text(cell(order, column.id)),
        detailBuilder: (context, order) => Text(order.$3),
      ),
    ),
  );
}
```
