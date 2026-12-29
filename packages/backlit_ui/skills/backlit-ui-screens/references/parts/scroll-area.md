# Scroll area: `BacklitScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`BacklitPagination`](pagination.md) for a long list in numbered pages.
- [`BacklitCarousel`](carousel.md) for a few items people look at one at a time.
- [`BacklitFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`BacklitScrollArea(…)`

- `required ScrollController controller`: The controller of the scroll view in `child`.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: Which way it scrolls.
- `bool alwaysShown = false`: Whether the thumb shows at rest, not only while scrolling or hovered.
- `bool focusable = true`: Whether the area takes focus, for the keyboard.
- `String? semanticLabel`: What a screen reader calls it.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      child: BacklitScrollArea(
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
