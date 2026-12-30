# Carousel: `StreamlineCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`StreamlineTabBar`](tabs.md) for sections people go to by name.
- [`StreamlineScrollArea`](scroll-area.md) for a long list.
- [`StreamlinePageDots`](page-dots.md) for the marks alone.

## How it is made

`StreamlineCarousel(…)`

- `required int itemCount`: The number of slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `StreamlineCarouselController? controller`: Turns the slides from outside.
- `int initialPage = 0`: The index of the first slide shown.
- `double viewportFraction = 1`: How much of the width a slide takes.
- `bool loop = false`: Whether the first slide follows the last.
- `Duration? autoplayInterval`: How often it turns by itself; null never does.
- `ValueChanged<int>? onPageChanged`: Called with the index of the new slide.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether the buttons and dots below it show.
- `double? height`: The height of the slides; null takes the available height, or 240 where that is unlimited.

Used with it: [`StreamlineButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = StreamlineCarouselController();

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
        StreamlineCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => StreamlineButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
