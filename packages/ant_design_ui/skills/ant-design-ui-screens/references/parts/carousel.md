# Carousel: `AntCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`AntTabs`](tabs.md) for sections people go to by name.
- [`AntScrollArea`](scroll-area.md) for a long list.
- [`AntPageIndicator`](page-dots.md) for the marks alone.

## How it is made

`AntCarousel(…)`

- `required int itemCount`: How many slides there are.
- `required IndexedWidgetBuilder itemBuilder`: A slide.
- `AntCarouselController? controller`: Turns it from outside.
- `int initialPage = 0`: The slide it opens on.
- `double viewportFraction = 1`: How much of the width a slide takes; under 1 its neighbours show beside it.
- `bool loop = false`: Whether the last slide leads on to the first.
- `Duration? autoplayInterval`: How often it turns by itself; never when null. It waits while a pointer or the keyboard is on it, and when the reader asked for less motion.
- `ValueChanged<int>? onPageChanged`: Called with the slide it turns to.
- `String? semanticLabel`: What a screen reader calls it.
- `bool showIndicator = true`: Whether the short lines stand at its foot.
- `bool showArrows = false`: Whether arrows stand at its sides, for a pointer.
- `double? height`: How tall a slide is. When null it fills the height it is given, or takes 220 where that has no end.

Used with it: [`AntButton`](icon-button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = AntCarouselController();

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
        AntCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => ColoredBox(
            color: const Color(0xFF364D79),
            child: Center(
              child: Text(
                rooms[i],
                style: const TextStyle(color: Color(0xFFFFFFFF)),
              ),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => AntButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
