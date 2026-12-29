# Reorderable list: `ApplianceReorderableList`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`ApplianceDataTable`](data-table.md) for rows sorted by a value.
- [`ApplianceBoard`](board.md) for cards in several columns.
- [`ApplianceAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`ApplianceReorderableList<T>(…)`

- `required List<T> items`: The items, in order.
- `required void Function(int, int) onReorder`: Moves the item at the first index to the second.
- `required String Function(T) labelOf`: An item's name for a screen reader.
- `String Function(T)? title`: A row's label.
- `String? Function(T)? subtitle`: A row's second line.
- `Widget Function(BuildContext, T)? itemBuilder`: What a row holds before its grip, laid out as given; null: `title` and `subtitle`.
- `bool shrinkWrap = true`: Whether it is as tall as its rows (inside another scroll view).

Used with it: [`ApplianceButton`](button.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        SizedBox(
          height: 150,
          child: ApplianceReorderableList<String>(
            items: stops,
            labelOf: (stop) => stop,
            title: (stop) => stop,
            onReorder: move,
          ),
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text('Move first down'),
          onPressed: () => move(0, 1),
        ),
      ],
    ),
  );
}
```
