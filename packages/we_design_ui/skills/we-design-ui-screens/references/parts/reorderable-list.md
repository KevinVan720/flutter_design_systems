# Reorderable list: `WeReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`WeDataTable`](data-table.md) for rows sorted by a value.
- [`WeBoard`](board.md) for cards in several columns.
- [`WeAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`WeReorderableList<T>(…)`

- `required List<T> items`: The rows' items, in order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`, counted once it has left.
- `required String Function(T) labelOf`: An item's words, for its row and for a screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: What stands in a row; its `labelOf` when null.
- `Object Function(T)? keyOf`: What names an item for good; the item itself when null.
- `bool longPressToDrag = true`: Whether a long press anywhere on a row picks it up.
- `bool shrinkWrap = true`: Whether the list is as tall as its rows; else it fills its place and scrolls.
- `ScrollController? controller`: Its scroll position.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeListGroup(
          children: [
            WeReorderableList<String>(
              items: stops,
              labelOf: (stop) => stop,
              onReorder: move,
            ),
          ],
        ),
        const SizedBox(height: 12),
        WeButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
