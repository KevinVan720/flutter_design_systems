# Scroll area: `RetroDesktopScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`RetroDesktopPagination`](pagination.md) for a long list in numbered pages.
- [`RetroDesktopFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`RetroDesktopScrollArea(…)`

- `RetroDesktopStyle? trackStyle`: The track's style, over the theme's `scrollTrackTheme`: its fill and its side.
- `required ScrollController controller`: Controls the scroll position. Give the child scroll view the same controller.
- `required Widget child`: The scroll view, on controller.
- `Axis axis = Axis.vertical`: Which way it scrolls.
- `String? semanticLabel`: Its name for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SizedBox(
        height: 150,
        child: RetroDesktopScrollArea(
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
    ),
  );
}
```
