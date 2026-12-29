# Reorderable list: `PolariscopeReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`PolariscopeDataTable`](data-table.md) for rows sorted by a value.
- [`PolariscopeBoard`](board.md) for cards in several columns.
- [`PolariscopeAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`PolariscopeReorderableList<T>(…)`

- `required List<T> items`: The rows' items, in order.
- `required void Function(int, int) onReorder`: Called to move the item at `from` to `to`.
- `required String Function(T) labelOf`: An item's words, for its row and for the screen reader.
- `Widget Function(BuildContext, T)? itemBuilder`: A row's content; its `labelOf` in body text when null.
- `Object Function(T)? keyOf`: An item's lasting key; the item itself when null.
- `bool longPressToDrag = true`: Whether a long press anywhere on a row picks it up.
- `bool shrinkWrap = true`: Whether the list is as tall as its rows (true) or fills and scrolls.
- `ScrollController? controller`: Its scroll position.

Used with it: [`PolariscopeButton`](button.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
