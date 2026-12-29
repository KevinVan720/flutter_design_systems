# Reorderable list: `HologramReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`HologramDataTable`](data-table.md) for rows sorted by a value.
- [`HologramBoard`](board.md) for cards in several columns.
- [`HologramAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`HologramReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called when an item moves from `from` to `to` (indices before the move).
- `required String Function(T) labelOf`: An item's words, and what a screen reader hears of it.
- `Widget Function(BuildContext, T)? itemBuilder`: An item's content; null for its words.
- `Object Function(T)? keyOf`: An item's identity across moves; null for the item itself.
- `bool longPressToDrag = true`: Whether a long press anywhere on an item lifts it.
- `bool shrinkWrap = false`: Whether the list is as tall as its items, in a scroll view of the app's.
- `ScrollController? controller`: Its scroll controller.
- `EdgeInsetsGeometry? padding`: Room round the items.

Used with it: [`HologramButton`](button.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HologramReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
          shrinkWrap: true,
        ),
        const SizedBox(height: 12),
        HologramButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
