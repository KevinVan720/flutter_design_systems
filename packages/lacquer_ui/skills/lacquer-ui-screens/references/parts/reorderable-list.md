# Reorderable list: `LacquerReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`LacquerDataTable`](data-table.md) for rows sorted by a value.
- [`LacquerBoard`](board.md) for cards in several columns.
- [`LacquerAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`LacquerReorderableList<T>(…)`

- `required List<T> items`: The rows, in order.
- `required void Function(int, int) onReorder`: A row moved: its index `from`, and the index it now sits before, `to`.
- `required Widget Function(BuildContext, T) itemBuilder`: A row's content, after its grip.
- `required String Function(T) labelOf`: What a screen reader calls a row.
- `bool shrinkWrap = true`: Whether it sizes to its rows (inside another scroll).

Used with it: [`LacquerListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      child: LacquerReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => LacquerListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
