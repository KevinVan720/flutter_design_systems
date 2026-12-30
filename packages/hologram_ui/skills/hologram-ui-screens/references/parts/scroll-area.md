# Scroll area: `HologramScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`HologramPagination`](pagination.md) for a long list in numbered pages.
- [`HologramCarousel`](carousel.md) for a few items people look at one at a time.
- [`HologramFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`HologramScrollArea(…)`

- `required ScrollController controller`: The controller of the scroll view in `child`.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: The direction it scrolls in.
- `bool alwaysShown = false`: Whether the scrollbar is always shown, or only while it scrolls and under the pointer.
- `bool focusable = true`: Whether the area takes the keyboard focus.
- `String? semanticLabel`: The name for a screen reader.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      child: HologramScrollArea(
        controller: scroll,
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
