# Bottom navigation bar: `NeumorphicNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`NeumorphicNavigationRail`](navigation-rail.md) on a wider window.
- [`NeumorphicNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`NeumorphicTabBar`](tabs.md) for the sections of one page.

## How it is made

`NeumorphicNavigationBar(…)`

- `required List<NeumorphicNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `NeumorphicShellAction? action`: An optional prominent action placed among the destinations.
- `Widget? header`: What stands over the tabs in the same slab: a screen's own foot (a cart's total and its action).

## Its pieces

`NeumorphicNavItem(…)`

- `required Widget label`: `label` on the sidebar and in the tab bar; `short` if the tab needs less.
- `required Widget icon`: The glyph displayed with the content.
- `Widget? short`: An abbreviated label for compact navigation.
- `Widget? count`: A plain figure at the end of the sidebar's row.
- `Widget? badge`: Something waiting on you: a figure on the accent, on the sidebar's row and over the tab's glyph.
- `String? badgeLabel`: Spoken description of a badge, such as "3 new".
- `VoidCallback? onPressed`: Called when the item is activated.

`NeumorphicShellAction(…)`

- `required IconData icon`: The glyph the action wears.
- `required void Function(BuildContext) onPressed`: What the action does, run with a context under the app's navigator (or router).
- `String? label`: What the action does, announced for an icon-only key, and printed beside the glyph on a desktop's sidebar.
- `bool accent = true`: Whether the action is the app's standing invitation, drawn in the accent rather than as a plain moulded key.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      NeumorphicNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
