# Reorderable list: `CyberdeckReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`CyberdeckDataTable`](data-table.md) for rows sorted by a value.
- [`CyberdeckBoard`](board.md) for cards in several columns.
- [`CyberdeckAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`CyberdeckReorderableList<T>(…)`

- `required List<T> items`: Ordered items.
- `required void Function(int, int) onReorder`: Called when an item moves from index `from` to `to`.
- `required String Function(T) labelOf`: Display text for each item.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds a row's content beside its grip; `labelOf`'s words in the body surface when null.
- `bool shrinkWrap = true`: Whether to shrink-wrap to content height.

Used with it: [`CyberdeckButton`](button.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        SizedBox(
          height: 150,
          child: CyberdeckReorderableList<String>(
            items: stops,
            labelOf: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        CyberdeckButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
