# Navigation drawer: `HologramNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`HologramTreeView`](tree-view.md) for folders within folders.

## How it is made

`HologramNavigationRail(…)`

- `required List<HologramDestination> destinations`: The places: `HologramDestination`s, each a glyph and a name.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `bool extended = false`: True for the sidebar: rows of glyph and name.
- `Widget? header`: The sidebar's header.
- `Widget? action`: A key over the places: the main action.
- `Widget? footer`: The sidebar's foot.

## Its pieces

`HologramDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, also what a screen reader says unless `semanticLabel` is given.
- `String? semanticLabel`: What a screen reader says for it, where the icon says more than the name does: "Today, 3 questions" for one with a badge.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  static const destinations = [
    HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];
  int selected = 0;

  @override
  // The drawer: the rail extended into a sidebar of named places, on a
  // phone as on a desktop.
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Row(
      children: [
        HologramNavigationRail(
          extended: true,
          header: const Text('Workspace'),
          destinations: destinations,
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
