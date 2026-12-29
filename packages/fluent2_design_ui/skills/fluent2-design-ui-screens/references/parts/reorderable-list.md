# Reorderable list: `Fluent2ReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`Fluent2DataGrid`](data-table.md) for rows sorted by a value.
- [`Fluent2Board`](board.md) for cards in several columns.
- [`Fluent2AnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`Fluent2ReorderableListView<T>(…)`

- `required List<T> items`: The rows, in order.
- `required void Function(int, int) onReorder`: Told a row's move, from and to.
- `required String Function(T) labelOf`: A row's name, for its handle and the announcement.
- `required Widget Function(BuildContext, T) itemBuilder`: A row's content.
- `bool shrinkWrap = false`: Whether the list takes only the height its rows need.

Used with it: [`Fluent2ListItem`](list-row.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      child: Fluent2ReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        shrinkWrap: true,
        itemBuilder: (context, stop) => Fluent2ListItem(
          title: Text(stop),
          subtitle: Text('Make first'),
          onTap: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
```
