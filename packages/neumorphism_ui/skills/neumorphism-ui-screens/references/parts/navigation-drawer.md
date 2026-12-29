# Navigation drawer: `NeumorphicNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`NeumorphicNavigationRail`](navigation-rail.md) for a few places with short names.
- [`NeumorphicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`NeumorphicTreeView`](tree-view.md) for folders within folders.

## How it is made

`NeumorphicNavigationDrawer(…)`

- `required List<NeumorphicNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: Optional content above the destinations.
- `Widget? footer`: Optional content below the destinations.
- `String? semanticLabel`: An accessible name for this navigation region.
- `double width = 280`: The preferred width in logical pixels, at most the screen less 56, a strip of the page to press on.

## Its pieces

`NeumorphicNavItem(…)`

- `required Widget label`: `label` on the sidebar and in the tab bar; `short` if the tab needs less.
- `required Widget icon`: The glyph displayed with the content.
- `Widget? short`: An abbreviated label for compact navigation.
- `Widget? count`: A plain figure at the end of the sidebar's row.
- `Widget? badge`: Something waiting on you: a figure on the accent, on the sidebar's row and over the tab's glyph.
- `String? badgeLabel`: Spoken description of a badge, such as "3 new".
- `VoidCallback? onPressed`: Called when the item is activated.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    NeumorphicNavItem(
      label: Text('Home'),
      short: Text('Home'),
      icon: Icon(NeumorphicGlyphs.house),
    ),
    NeumorphicNavItem(
      label: Text('Search'),
      short: Text('Search'),
      icon: Icon(NeumorphicGlyphs.search),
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
            child: NeumorphicNavigationDrawer(
              items: destinations,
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
