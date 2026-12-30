# Scroll area: `HologramScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`HologramPagination`](pagination.md) for a long list in numbered pages.
- [`HologramCarousel`](carousel.md) for a few items people look at one at a time.
- [`HologramFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`HologramScrollArea(…)`

- `required ScrollController controller`: The controller its scroll view scrolls with.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: Which way it scrolls.
- `bool alwaysShown = false`: Whether the bar shows at rest; otherwise while it scrolls and under a pointer.
- `bool focusable = true`: Whether the area takes the keyboard focus.
- `String? semanticLabel`: What a screen reader calls the area.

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
