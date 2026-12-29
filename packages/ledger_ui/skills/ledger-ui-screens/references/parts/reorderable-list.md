# Reorderable list: `LedgerReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`LedgerDataTable`](data-table.md) for rows sorted by a value.
- [`LedgerBoard`](board.md) for cards in several columns.
- [`LedgerAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`LedgerReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Moves the item at `from` to `to`, both counted before the move.
- `required String Function(T) labelOf`: What a screen reader calls an item.
- `required Widget Function(BuildContext, T) itemBuilder`: A line's content, beside its grip.
- `Object Function(T)? keyOf`: Returns a stable identity for each item as its position changes.

Used with it: [`LedgerRow`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];
  void move(int from, int to) {
    setState(() {
      final stop = stops.removeAt(from);
      stops.insert(to, stop);
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 200,
      child: LedgerReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => LedgerRow(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
