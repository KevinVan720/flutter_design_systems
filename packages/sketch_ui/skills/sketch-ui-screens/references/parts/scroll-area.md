# Scroll area: `SketchScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`SketchPagination`](pagination.md) for a long list in numbered pages.
- [`SketchCarousel`](carousel.md) for a few items people look at one at a time.
- [`SketchFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`SketchScrollArea(…)`

- `required ScrollController controller`: Its scroll position; the caller makes it and disposes it.
- `required Widget child`: What scrolls: a scroll view on `controller`.
- `Axis axis = Axis.vertical`: Which way it scrolls.
- `String? semanticLabel`: What a screen reader calls it.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      child: SketchScrollArea(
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
