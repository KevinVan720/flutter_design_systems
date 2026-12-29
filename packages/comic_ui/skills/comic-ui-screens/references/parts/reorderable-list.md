# Reorderable list: `ComicReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ComicDataTable`](data-table.md) for rows sorted by a value.
- [`ComicBoard`](board.md) for cards in several columns.
- [`ComicAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ComicReorderableListView<T>(…)`

- `required List<T> items`: The rows, in their order.
- `required void Function(int, int) onReorder`: Told the row moved from one index to another.
- `required Widget Function(BuildContext, T) itemBuilder`: Draws a row's content.
- `required String Function(T) labelOf`: What a screen reader calls a row.
- `Object Function(T)? keyOf`: A row's identity, when the item itself is not.
- `bool shrinkWrap = false`: Whether the list is only as tall as its rows.
- `ScrollController? controller`: The scroll position.
- `EdgeInsetsGeometry? padding`: Space around the rows.

Used with it: [`ComicListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => ComicListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          semanticLabel: '$stop, make first',
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
