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
- `ScrollController? controller`: The scroll controller; null creates one.
- `Axis axis = Axis.vertical`: The direction it scrolls in.
- `double? height`: Its height, which it needs on a page that scrolls the same way.
- `double? width`: Its width, which it needs in a row when it scrolls sideways.
- `bool alwaysShown = false`: Whether the scroll bar always shows.
- `String? semanticLabel`: The name for a screen reader.
- `OutlinedBorder? shape`: The shape it is cut to; the theme's small one when null.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space around `child`, which scrolls with it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
