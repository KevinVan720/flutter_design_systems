# Reorderable list: `CarbonReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`CarbonDataTable`](data-table.md) for rows sorted by a value.
- [`CarbonBoard`](board.md) for cards in several columns.
- [`CarbonAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`CarbonReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Called with an item's old place and its new one.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds an item's row.
- `required String Function(T) labelOf`: An item's name, for a screen reader.
- `bool shrinkWrap = true`: Whether the list sizes itself to its rows.

Used with it: [`CarbonListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      child: CarbonReorderableList<String>(
        items: stops,
        labelOf: (stop) => stop,
        shrinkWrap: true,
        onReorder: move,
        itemBuilder: (context, stop) => CarbonListTile(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
