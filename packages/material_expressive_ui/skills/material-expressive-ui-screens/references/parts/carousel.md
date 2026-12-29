# Carousel: `ExpressiveCarouselView`

A carousel shows a short series of items that people move through sideways.

**Use it** for a few things worth a look each, such as the rooms of a house.

**Use instead:**

- [`ExpressiveTabBar`](tabs.md) for sections people go to by name.
- [`ExpressiveScrollArea`](scroll-area.md) for a long list.
- [`ExpressivePageDots`](page-dots.md) for the marks alone.

## How it is made

`ExpressiveCarouselView.multiBrowse(…)`

- `required int itemCount`: How many items there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds item index's content, laid out at the focal size and masked.
- `double? preferredItemWidth`
- `double? height`: Sets the height of the media frame.
- `double itemSpacing = 0`: The gap between items.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: Insets before the first and after the last item (main axis), and above and below the items (cross axis).
- `ExpressiveCorner itemCorner = ExpressiveCorner.extraLarge`: The corner every item's mask is rounded by.
- `ExpressiveCarouselController? controller`: Drives the carousel and reports its current item.
- `ValueChanged<int>? onItemTap`: Receives the index of the tapped slide.
- `String? semanticLabel`: What a screen reader calls the carousel.
- `double minSmallItemWidth = ExpressiveCarouselBehavior.minSmallItemSize`: The smallest a small item may be (Compose's MinSmallItemSize).
- `double maxSmallItemWidth = ExpressiveCarouselBehavior.maxSmallItemSize`: The largest a small item may be (Compose's MaxSmallItemSize).

`ExpressiveCarouselView.uncontained(…)`: Compose's `HorizontalUncontainedCarousel`: items `itemWidth` wide (half the carousel when null), scrolling freely. Also takes `double? itemWidth`. Without `preferredItemWidth`, `minSmallItemWidth`, `maxSmallItemWidth`.

`ExpressiveCarouselView.hero(…)`: Compose's `HorizontalCenteredHeroCarousel`: one large item (at most `maxItemWidth`; the whole carousel less the small items when null) between two small ones. Also takes `double? maxItemWidth`. Without `preferredItemWidth`.

`ExpressiveCarouselView.fullScreen(…)`: Material's full-screen carousel: one item filling the box, paged vertically one item per swipe (Compose's carousel on its vertical path, with the hero strategy's single large item). Without `preferredItemWidth`, `height`, `padding`, `minSmallItemWidth`, `maxSmallItemWidth`.

## Its pieces

`ExpressiveCarouselController(…)`

- `int initialItem = 0`: The item the carousel starts on.

`ExpressiveCorner`: `none`, `extraSmall`, `small`, `medium`, `large`, `largeIncreased`, `extraLarge`, `extraLargeIncreased`, `extraExtraLarge`, `full`

Used with it: [`ExpressiveFilledButton`](button.md), [`ExpressiveOutlinedButton`](buttons.md).

## Browse the rooms

Move from the Hall to the Studio, then return. Try the carousel’s navigation as well as dragging the slides. Most examples also turn the carousel from buttons of their own through its controller, as a `PageController` turns a `PageView`: drag to the Studio, and **Back to the Hall** (or **Previous**) turns it back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});
  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  final pages = ExpressiveCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, room) => ExpressiveCarouselView.uncontained(
            controller: pages,
            height: 90,
            itemWidth: room.maxWidth,
            itemCount: rooms.length,
            semanticLabel: 'Rooms',
            itemBuilder: (context, i) => Center(child: Text(rooms[i])),
          ),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Wrap(
            spacing: 8,
            children: [
              ExpressiveOutlinedButton(
                onPressed: pages.currentItem > 0
                    ? () => pages.animateToItem(pages.currentItem - 1)
                    : null,
                child: Text('Previous'),
              ),
              ExpressiveFilledButton(
                onPressed: pages.currentItem < rooms.length - 1
                    ? () => pages.animateToItem(pages.currentItem + 1)
                    : null,
                child: Text('Next'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
```
