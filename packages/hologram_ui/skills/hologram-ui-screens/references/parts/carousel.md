# Carousel: `HologramCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`HologramTabs`](tabs.md) for sections people go to by name.
- [`HologramScrollArea`](scroll-area.md) for a long list.
- [`HologramPageDots`](page-dots.md) for the marks alone.

## How it is made

`HologramCarousel(…)`

- `required int itemCount`: The number of slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `HologramCarouselController? controller`: Moves it from code.
- `int initialPage = 0`: The index of the first slide to show.
- `double aspectRatio = 16 / 9`: The width of the slides divided by their height.
- `bool loop = false`: Whether the first slide follows the last one.
- `Duration? autoplayInterval`: How long each slide stays before the next one comes; null doesn't change them.
- `ValueChanged<int>? onPageChanged`: Called with the index of the new slide.
- `String? semanticLabel`: The name for a screen reader.
- `bool showControls = true`: Whether the buttons and dots are shown.
- `String playLabel = 'Play'`: The name of the button that starts it, for a screen reader.
- `String pauseLabel = 'Pause'`: The name of the button that pauses it, for a screen reader.

Used with it: [`HologramButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = HologramCarouselController();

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
        HologramCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          aspectRatio: 3,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => HologramButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
