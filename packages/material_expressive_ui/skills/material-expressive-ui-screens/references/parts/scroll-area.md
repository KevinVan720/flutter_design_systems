# Scroll area: `ExpressiveScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`ExpressivePagination`](pagination.md) for a long list in numbered pages.
- [`ExpressiveCarouselView`](carousel.md) for a few items people look at one at a time.
- [`ExpressiveFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`ExpressiveScrollArea(…)`

- `required ScrollController controller`: The controller child scrolls on.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: The way it scrolls.
- `bool alwaysShown = false`: Whether the thumb stays while there is anything to scroll.
- `bool focusable = true`: Whether the area is a tab stop of its own.
- `String? semanticLabel`: What a screen reader calls the area.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the area takes focus when first built (with focusable).

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      child: ExpressiveScrollArea(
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
