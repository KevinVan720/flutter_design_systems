# Scroll area: `NothingScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`NothingPagination`](pagination.md) for a long list in numbered pages.
- [`NothingCarousel`](carousel.md) for a few items people look at one at a time.
- [`NothingFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`NothingScrollArea(…)`

- `required ScrollController controller`: The scroll controller of `child`.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: Whether it scrolls down or sideways.
- `bool alwaysShown = false`: Whether the scroll bar is always visible.
- `bool focusable = true`: Whether the area can have the keyboard focus.
- `String? semanticLabel`: The name for a screen reader.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});

  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 150,
      child: NothingScrollArea(
        controller: scroll,
        semanticLabel: 'Route stops',
        child: ListView(
          controller: scroll,
          children: [
            for (var stop = 1; stop <= 12; stop++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Stop $stop'),
              ),
          ],
        ),
      ),
    ),
  );
}
```
