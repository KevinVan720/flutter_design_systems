# Navigation drawer: `RetroDesktopNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`RetroDesktopNavigationRail`](navigation-rail.md) for a few places with short names.
- [`RetroDesktopNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`RetroDesktopTreeView`](tree-view.md) for folders within folders.

## How it is made

`RetroDesktopNavigationDrawer(…)`

- `required List<RetroDesktopNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: Optional content above the main items.
- `Widget? footer`: Optional content below the main items.
- `String? semanticLabel`: The visible or accessible name of this part.

Used with it: [`RetroDesktopNavItem`](page.md), [`RetroDesktopSurface`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    RetroDesktopNavItem(
      label: 'Home',
      short: 'Home',
      icon: Icon(RetroDesktopGlyphs.folder),
    ),
    RetroDesktopNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(RetroDesktopGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: RetroDesktopSurface(
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RetroDesktopNavigationDrawer(
                items: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(selected == 0 ? 'Home page' : 'Search page'),
        ],
      ),
    ),
  );
}
```
