# Carousel: `PolariscopeCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`PolariscopeTabBar`](tabs.md) for sections people go to by name.
- [`PolariscopeScrollArea`](scroll-area.md) for a long list.
- [`PolariscopePageDots`](page-dots.md) for the marks alone.

## How it is made

`PolariscopeCarousel(…)`

- `required int itemCount`: How many slides.
- `required IndexedWidgetBuilder itemBuilder`: A slide.
- `PolariscopeCarouselController? controller`: Turns the slides from outside.
- `int initialPage = 0`: The slide it opens on.
- `double viewportFraction = 1`: How much of the width a slide takes; under 1 the next one peeks in.
- `bool loop = false`: Whether the last slide leads on to the first.
- `Duration? autoplayInterval`: How often it turns by itself; null for never. It stops while it is hovered or focused, and under Reduce Motion.
- `ValueChanged<int>? onPageChanged`: Called with the slide it turns to.
- `String? semanticLabel`: What a screen reader calls it.
- `bool showControls = true`: Whether the keys and dots show under it.
- `double? height`: The frame's height; null fills the height it is given, or takes 240 where that is unbounded.

Used with it: [`PolariscopeButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = PolariscopeCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        PolariscopeCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => PolariscopeButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
