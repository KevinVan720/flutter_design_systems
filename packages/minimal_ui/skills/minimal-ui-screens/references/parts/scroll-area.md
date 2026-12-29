# Scroll area: `MinimalScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`MinimalPagination`](pagination.md) for a long list in numbered pages.
- [`MinimalCarouselView`](carousel.md) for a few items people look at one at a time.
- [`MinimalFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`MinimalScrollArea(…)`

- `required Widget child`: The content.
- `ScrollController? controller`: The scroll position, when the caller holds it.
- `Axis axis = Axis.vertical`: Which way it scrolls.
- `double? height`: Its height, for a vertical area in a page that scrolls itself.
- `double? width`: Its width, for a sideways area in a row.
- `bool alwaysShown = false`: Show the scrollbar whenever there is anything to scroll.
- `String? semanticLabel`: What a screen reader calls the region.
- `OutlinedBorder? shape`: Chooses the outline of the component.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: Space round the content, inside the scrolling.
- `FocusNode? focusNode`: The area's keyboard stop (the arrow and page keys scroll it).
- `bool autofocus = false`: Whether it takes focus when it first shows.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseStops extends StatelessWidget {
  const BrowseStops({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: MinimalScrollArea(
      height: 150,
      semanticLabel: 'Route stops',
      alwaysShown: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var stop = 1; stop <= 12; stop++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Stop $stop'),
            ),
        ],
      ),
    ),
  );
}
```
