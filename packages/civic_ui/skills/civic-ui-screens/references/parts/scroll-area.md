# Scroll area: `CivicScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`CivicPagination`](pagination.md) for a long list in numbered pages.
- [`CivicCarousel`](carousel.md) for a few items people look at one at a time.
- [`CivicFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`CivicScrollArea(…)`

- `required ScrollController controller`: The controller of the scroll view in `child`.
- `required Widget child`: The scroll view, with `controller`.
- `Axis axis = Axis.vertical`: The direction in which it scrolls.
- `bool focusable = false`: Whether it takes the focus, to scroll it with the keyboard.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`CivicListRow`](list-row.md).

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});
  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final stops = ScrollController();
  @override
  void dispose() {
    stops.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: CivicScrollArea(
      controller: stops,
      focusable: true,
      semanticLabel: 'Route stops',
      child: ListView(
        controller: stops,
        children: [
          for (var stop = 1; stop <= 12; stop++)
            CivicListRow(title: Text('Stop $stop')),
        ],
      ),
    ),
  );
}
```
