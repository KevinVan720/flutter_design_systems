# Reorderable list: `ExpressiveReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ExpressiveDataTable`](data-table.md) for rows sorted by a value.
- [`ExpressiveBoard`](board.md) for cards in several columns.
- [`ExpressiveAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ExpressiveReorderableListView(…)`

- `required int itemCount`: How many items.
- `required IndexedWidgetBuilder itemBuilder`: Builds the content for each item.
- `required void Function(int, int) onReorder`: Reports the old index and the new index after removal.
- `bool segmented = true`: Whether the items are segments.
- `Color? containerColor`: The items' container colour at rest.

## Its pieces

`ExpressiveReorderHandle(…)`

- `required int index`: The item's index in its list.
- `String? semanticLabel`: What a screen reader says for the handle (the strings' `reorder` when null).

Used with it: [`ExpressiveListTile`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: SingleChildScrollView(
      child: ExpressiveReorderableListView(
        itemCount: stops.length,
        onReorder: move,
        itemBuilder: (context, i) => ExpressiveListTile(
          key: ValueKey(stops[i]),
          title: Text(stops[i]),
          subtitle: const Text('Make first'),
          onTap: () => move(i, 0),
          trailing: ExpressiveReorderHandle(index: i),
        ),
      ),
    ),
  );
}
```
