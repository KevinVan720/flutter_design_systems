# Reorderable list: `TermReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`TermDataTable`](data-table.md) for rows sorted by a value.
- [`TermBoard`](board.md) for cards in several columns.
- [`TermAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`TermReorderableList<T>(…)`

- `required List<T> items`: The items in their current order.
- `required void Function(int, int) onReorder`: Receives the old index and the new index after removal.
- `required String Function(T) labelOf`: Returns a readable name for an item.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the content for each item.
- `Object Function(T)? keyOf`: Provides a stable identity for an item as its position changes.
- `bool shrinkWrap = false`: Sizes the list to its rows.

Used with it: [`TermListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        shrinkWrap: true,
        onReorder: move,
        itemBuilder: (context, stop) => TermListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
