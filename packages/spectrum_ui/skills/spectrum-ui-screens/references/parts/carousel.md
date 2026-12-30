# Carousel: `SpectrumCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`SpectrumTabs`](tabs.md) for sections people go to by name.
- [`SpectrumScrollArea`](scroll-area.md) for a long list.
- [`SpectrumPageDots`](page-dots.md) for the marks alone.

## How it is made

`SpectrumCarousel(…)`

- `required int itemCount`: The number of pages.
- `required IndexedWidgetBuilder itemBuilder`: Builds a page.
- `SpectrumCarouselController? controller`: Turns the pages from outside; null creates one.
- `int initialPage = 0`: The index of the page shown at first.
- `double viewportFraction = 1`: The width of a page, as a fraction of the carousel; below 1 the next pages are partly visible.
- `bool loop = false`: Whether the first page follows the last.
- `Duration? autoplayInterval`: The time after which it turns by itself; null for never.
- `ValueChanged<int>? onPageChanged`: Called with the index of the page when it changes.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether the buttons and dots are shown below it.
- `double? height`: The height of a page; when null, the available height, or 220 where that has no limit.

Used with it: [`SpectrumButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = SpectrumCarouselController();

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
        SpectrumCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 110,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => SpectrumButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
