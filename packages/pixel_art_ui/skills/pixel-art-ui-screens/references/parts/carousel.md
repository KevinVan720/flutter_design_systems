# Carousel: `PixelCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`PixelTabBar`](tabs.md) for sections people go to by name.
- [`PixelScrollArea`](scroll-area.md) for a long list.
- [`PixelPageDots`](page-dots.md) for the marks alone.

## How it is made

`PixelCarousel(…)`

- `required int itemCount`: The number of slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `PixelCarouselController? controller`: Turns the pages from outside; null creates one.
- `int initialPage = 0`: The page shown at first.
- `double aspectRatio = 16 / 9`: The width divided by the height.
- `bool loop = false`: Whether the first page follows the last.
- `Duration? autoplayInterval`: The time after which it turns by itself; null for never.
- `ValueChanged<int>? onPageChanged`: Called with the index of the page when it changes.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether the buttons and dots are shown below it.

Used with it: [`PixelButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = PixelCarouselController();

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
        PixelCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 4,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => PixelButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
