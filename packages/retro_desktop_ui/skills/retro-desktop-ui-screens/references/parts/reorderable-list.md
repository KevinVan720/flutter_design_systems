# Reorderable list: `RetroDesktopReorderableListView`

A reorderable list lets people put its rows in their own order.

**Use it** when the order is theirs to choose, such as the stops of a trip.

**Use instead:**

- [`RetroDesktopDataTable`](data-table.md) for rows sorted by a value.
- [`RetroDesktopBoard`](board.md) for cards in several columns.
- [`RetroDesktopAnimatedRows`](animated-rows.md) for rows that come and go by themselves.

## How it is made

`RetroDesktopReorderableListView<T>(…)`

- `required List<T> items`: The rows' values, in order.
- `required void Function(int, int) onReorder`: Reports the old index and the new index after removal.
- `required String Function(T) labelOf`: A row's name for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds the content for each item.
- `Object Function(T)? keyOf`: Returns a stable identity for each item as its position changes.
- `bool shrinkWrap = true`: Whether the list takes only its rows' height.
- `String? gripLabel`: The grip's name for a screen reader.
- `MouseCursor? mouseCursor`: The cursor over a grip (hovered) and, while a row is dragged, over the grips and the whole list (dragged); a `WidgetStateMouseCursor` resolves per state.

Used with it: [`RetroDesktopListTile`](list-row.md), [`RetroDesktopSurface`](page.md).

## Order the stops

Move Park below Market, then move it back. A row labelled Make first can also be activated to bring that stop to the top.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SizedBox(
        height: 200,
        child: RetroDesktopReorderableListView<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
          itemBuilder: (context, stop) => RetroDesktopListTile(
            title: Text(stop),
            subtitle: Text('Make first'),
            semanticLabel: '$stop, make first',
            onPressed: () => move(stops.indexOf(stop), 0),
          ),
        ),
      ),
    ),
  );
}
```
