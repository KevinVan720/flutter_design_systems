# Reorderable list: `SpectrumReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`SpectrumDataTable`](data-table.md) for rows sorted by a value.
- [`SpectrumBoard`](board.md) for cards in several columns.
- [`SpectrumAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`SpectrumReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called with the old and the new position when an item is moved.
- `required String Function(T) labelOf`: The text of an item. A screen reader reads it too.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content of a row. By default it shows the item's text.
- `Object Function(T)? keyOf`: A key that stays the same for an item. By default the item itself.
- `bool longPressToDrag = true`: Whether you can press and hold anywhere on a row to pick it up.
- `bool shrinkWrap = true`: Whether the list is only as tall as its rows. When false it fills the space and scrolls.
- `ScrollController? controller`: The scroll controller of the list.

Used with it: [`SpectrumButton`](button.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        // Lines up with the text of the rows.
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: SpectrumButton(
            onPressed: () => move(0, 1),
            child: const Text('Move first down'),
          ),
        ),
      ],
    ),
  );
}
```
