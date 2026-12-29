# Scroll area: `HyperScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`HyperPagination`](pagination.md) for a long list in numbered pages.
- [`HyperCarousel`](carousel.md) for a few items people look at one at a time.
- [`HyperFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`HyperScrollArea(…)`

- `required ScrollController controller`: The scroll controller of the content.
- `required Widget child`: The scrolling content, such as a `ListView`.
- `Axis axis = Axis.vertical`: The direction it scrolls in.
- `bool alwaysShown = false`: Whether the scroll bar is always visible. Otherwise it shows while you scroll or point at it.
- `bool focusable = true`: Whether the area can take the focus, to scroll with the keyboard.
- `String? semanticLabel`: The name of the area, for a screen reader.

Used with it: [`HyperCard`](card.md).

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    child: HyperCard(
      child: SizedBox(
        height: 150,
        child: HyperScrollArea(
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
