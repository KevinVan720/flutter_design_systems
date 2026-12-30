# Reorderable list: `PixelReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`PixelDataTable`](data-table.md) for rows sorted by a value.
- [`PixelBoard`](board.md) for cards in several columns.
- [`PixelAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`PixelReorderableList<T>(…)`

- `required List<T> items`: The rows.
- `required void Function(int, int) onReorder`: Called to move a row from one place to another.
- `required String Function(T) labelOf`: A row's label.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds a row's own content in place of its label.
- `Object Function(T)? keyOf`: The key of an item, different for each; the item itself when null.
- `bool longPressToDrag = true`: Whether a long press on the row lifts it, as well as its handle.
- `bool shrinkWrap = true`: Whether it is as tall as its rows; when false, it fills its parent and scrolls.
- `ScrollController? controller`: The scroll controller.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
```
