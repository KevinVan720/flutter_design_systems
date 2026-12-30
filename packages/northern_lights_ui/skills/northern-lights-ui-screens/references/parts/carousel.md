# Carousel: `AuroraCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`AuroraTabBar`](tabs.md) for sections people go to by name.
- [`AuroraScrollArea`](scroll-area.md) for a long list.
- [`AuroraPageDots`](page-dots.md) for the marks alone.

## How it is made

`AuroraCarousel(…)`

- `required int itemCount`: How many slides there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `AuroraCarouselController? controller`: Changes the slide from outside.
- `int initialPage = 0`: The slide it starts with.
- `double viewportFraction = 1`: How much of the width a slide takes.
- `bool loop = false`: Whether the first slide comes after the last one.
- `Duration? autoplayInterval`: How often it changes by itself; null for never.
- `ValueChanged<int>? onPageChanged`: Called with the new slide.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether it has buttons and dots below.
- `double? height`: The height of a slide.

Used with it: [`AuroraButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = AuroraCarouselController();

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
        AuroraCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => AuroraButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
