# Navigation drawer: `ComicNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ComicNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ComicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`ComicTreeView`](tree-view.md) for folders within folders.

## How it is made

`ComicNavigationDrawer(…)`

- `required List<ComicNavItem> destinations`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: Optional content above the destinations.
- `Widget? footer`: Optional content below the destinations.
- `String? semanticLabel`: Overrides the localized navigation label.
- `double width = 304`: How wide it stands where its parent leaves the width open, beside the page in a `Row`; a parent that bounds the width (a sheet, a sized column) sets it instead.

Used with it: [`ComicNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:comic_ui/comic_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ComicNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(ComicGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ComicNavigationDrawer(
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
