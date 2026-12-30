# Reorderable list: `CivicReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`CivicTable`](data-table.md) for rows sorted by a value.
- [`CivicBoard`](board.md) for cards in several columns.
- [`CivicAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`CivicReorderableList<T>(…)`

- `required List<T> items`: The rows, in order.
- `required void Function(int, int) onReorder`: Receives a row’s old and new positions.
- `required String Function(T) labelOf`: Says each row.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds a row of its own where its text is not enough.
- `Object Function(T)? keyOf`: The key of an item; the item itself when null.
- `String? moveUpLabel`: The word for “Move up” in the menu that a row’s grip opens.
- `String? moveDownLabel`: The word for “Move down” in the same menu.

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:civic_ui/civic_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Pier', 'Market', 'Park'];

  @override
  Widget build(BuildContext context) => CivicReorderableList<String>(
    items: stops,
    labelOf: (stop) => stop,
    onReorder: (from, to) =>
        setState(() => stops.insert(to, stops.removeAt(from))),
  );
}
```
