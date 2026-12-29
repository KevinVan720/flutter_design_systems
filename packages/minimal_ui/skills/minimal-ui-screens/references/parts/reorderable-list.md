# Reorderable list: `MinimalReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`MinimalDataTable`](data-table.md) for rows sorted by a value.
- [`MinimalBoard`](board.md) for cards in several columns.
- [`MinimalAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`MinimalReorderableListView<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Moves the item at `from` to `to`, counted after it left.
- `required String Function(T) labelOf`: What a screen reader calls an item.
- `required Widget Function(BuildContext, T) itemBuilder`: Paints a row's content, after the grip.
- `Object Function(T)? keyOf`: Returns a stable identity for each item as its position changes.
- `bool shrinkWrap = true`: Whether the list is only as tall as its rows (in a page that scrolls).
- `ScrollController? controller`: Its scroll position, when it scrolls itself.

Used with it: [`MinimalListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => MinimalListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
