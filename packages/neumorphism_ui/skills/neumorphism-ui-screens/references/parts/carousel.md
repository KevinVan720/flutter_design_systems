# Carousel: `NeumorphicCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`NeumorphicTabBar`](tabs.md) for sections people go to by name.
- [`NeumorphicScrollArea`](scroll-area.md) for a long list.
- [`NeumorphicPageDots`](page-dots.md) for the marks alone.

## How it is made

`NeumorphicCarouselView(…)`

- `required String semanticLabel`: The accessible name of the strip and its dots.
- `required List<Widget> children`: The items, one to a page.
- `double height = 220`: The items' height.
- `int initialPage = 0`: Selects the page shown initially.
- `RawCarouselController? controller`: Turns the carousel from your own buttons and reads the slide in view, as a PageController does for a PageView.
- `ValueChanged<int>? onChanged`: Reports the item that settled in view.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the strip takes focus when it first shows.
- `bool stepsBesideDots = false`: Stands the step back and on either side of the dots, at any width, with the strip across the whole width: for a strip a pointer turns where it is narrow, as in a dialog on a desktop, which has no swipe.

Used with it: [`NeumorphicButton`](button.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicCarouselView(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 112,
          children: [for (final room in rooms) Center(child: Text(room))],
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => NeumorphicButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
```
