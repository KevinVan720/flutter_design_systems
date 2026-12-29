# Carousel: `MinimalCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`MinimalTabBar`](tabs.md) for sections people go to by name.
- [`MinimalScrollArea`](scroll-area.md) for a long list.
- [`MinimalPageDots`](page-dots.md) for the marks alone.

## How it is made

`MinimalCarouselView(…)`

- `required List<Widget> children`: The slides, in order.
- `double? height`: The slides' height.
- `double viewportFraction = 1`: Each slide's share of the width.
- `bool loop = false`: Whether the last slide turns on to the first, and back.
- `Duration? autoplay`: Sets the interval between automatic advances.
- `int initialPage = 0`: The slide it starts on.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onPageChanged`: Called when the slide shown changes.
- `String? semanticLabel`: What a screen reader calls it.
- `bool showControls = true`: Whether the arrows, dots and pause show under the slides.
- `FocusNode? focusNode`: The carousel's keyboard stop (the arrow keys turn the slides).
- `bool autofocus = false`: Whether it takes focus when it first shows.

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

Used with it: [`MinimalButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalCarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => MinimalButton(
            variant: MinimalButtonVariant.secondary,
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
