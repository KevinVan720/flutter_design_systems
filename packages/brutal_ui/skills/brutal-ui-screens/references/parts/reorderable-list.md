# Reorderable list: `BrutalReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`BrutalDataTable`](data-table.md) for rows sorted by a value.
- [`BrutalBoard`](board.md) for cards in several columns.
- [`BrutalAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`BrutalReorderableList<T>(…)`

- `required List<T> items`: The rows, in order.
- `required void Function(int, int) onReorder`: Moves the row at `from` to `to`, an index in the list without it.
- `required Widget Function(BuildContext, T) itemBuilder`: What a row shows, beside its handle.
- `required String Function(T) labelOf`: What a screen reader calls a row.
- `bool shrinkWrap = true`: Whether the list is as tall as its rows (in a page that scrolls).

Used with it: [`BrutalListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      child: BrutalReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => BrutalListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
