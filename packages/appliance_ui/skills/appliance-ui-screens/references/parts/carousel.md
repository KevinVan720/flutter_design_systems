# Carousel: `ApplianceCarousel`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`ApplianceTabBar`](tabs.md) for sections people go to by name.
- [`ApplianceScrollArea`](scroll-area.md) for a long list.
- [`AppliancePageDots`](page-dots.md) for the marks alone.

## How it is made

`ApplianceCarousel(…)`

- `required int itemCount`: How many slides.
- `required IndexedWidgetBuilder itemBuilder`: Builds a slide.
- `double height = 200`: The window's height.
- `bool loop = false`: Whether the last slide turns to the first.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onPageChanged`: Called with the slide turned to.
- `String? semanticLabel`: Its name for a screen reader.

Used with it: [`ApplianceButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:appliance_ui/appliance_ui.dart';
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
        ApplianceCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          itemCount: rooms.length,
          itemBuilder: (context, i) => Center(child: Text(rooms[i])),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => ApplianceButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
