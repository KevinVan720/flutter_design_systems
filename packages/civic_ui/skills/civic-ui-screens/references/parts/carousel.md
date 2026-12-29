# Carousel: `CivicCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`CivicTabBar`](tabs.md) for sections people go to by name.
- [`CivicScrollArea`](scroll-area.md) for a long list.
- [`CivicPageDots`](page-dots.md) for the marks alone.

## How it is made

`CivicCarousel(…)`

- `required int itemCount`: How many slides there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds each slide.
- `required String semanticLabel`: Names the set of slides for a screen reader.
- `double height = 240`: The slides’ height.
- `double viewportFraction = 1`: Each slide's share of the view (under 1 shows the neighbours).
- `int initialPage = 0`: The slide it starts on.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onPageChanged`: Receives the slide now in sight.
- `String? previousLabel`: The label on the previous button.
- `String? nextLabel`: The label on the next button.

Used with it: [`CivicButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:civic_ui/civic_ui.dart';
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
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CivicCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 96,
          itemCount: rooms.length,
          itemBuilder: (context, index) => ColoredBox(
            color: context.civicTheme.surface,
            child: Center(
              child: Text(rooms[index], style: context.civicText.headingM),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Text(
                'Room ${pages.page + 1} of ${rooms.length}: ${rooms[pages.page]}',
              ),
              CivicButton.secondary(
                expand: false,
                onPressed: pages.page == 0
                    ? null
                    : () => pages.animateToPage(0),
                child: Text('Back to the ${rooms.first}'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
```
