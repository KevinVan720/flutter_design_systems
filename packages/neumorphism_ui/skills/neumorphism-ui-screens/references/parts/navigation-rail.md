# Navigation rail: `NeumorphicNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`NeumorphicNavigationBar`](navigation-bar.md) on a phone.
- [`NeumorphicNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`NeumorphicAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`NeumorphicNavigationRail(…)`

- `required List<NeumorphicNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? leading`: Optional content above the destinations (a menu key, a mark).
- `Widget? trailing`: Optional content at the rail's foot.
- `String? semanticLabel`: An accessible name for this navigation region.
- `double width = 88`: The rail's width in logical pixels, or more where the longest word of a name needs it.

## Its pieces

`NeumorphicNavItem(…)`

- `required Widget label`: `label` on the sidebar and in the tab bar; `short` if the tab needs less.
- `required Widget icon`: The glyph displayed with the content.
- `Widget? short`: An abbreviated label for compact navigation.
- `Widget? count`: A plain figure at the end of the sidebar's row.
- `Widget? badge`: Something waiting on you: a figure on the accent, on the sidebar's row and over the tab's glyph.
- `String? badgeLabel`: Spoken description of a badge, such as "3 new".
- `VoidCallback? onPressed`: Called when the item is activated.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeumorphicNavigationRail(
          items: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
