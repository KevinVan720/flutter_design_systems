# Carousel: `LacquerCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`LacquerTabBar`](tabs.md) for sections people go to by name.
- [`LacquerScrollArea`](scroll-area.md) for a long list.
- [`LacquerPageDots`](page-dots.md) for the marks alone.

## How it is made

`LacquerCarousel(…)`

- `required int itemCount`: How many slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `double aspectRatio = 16 / 9`: The frame's shape.
- `String? semanticLabel`: What a screen reader calls it.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onPageChanged`: A slide turned to.

Used with it: [`LacquerButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});
  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = RawCarouselController();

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
        LacquerCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 3.4,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => LacquerButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
