# Navigation drawer: `ClaySidebar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ClayNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ClayNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`ClayTree`](tree-view.md) for folders within folders.

## How it is made

`ClaySidebar(…)`

- `required List<ClayDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `Widget? header`: What stands above the places.
- `Widget? footer`: What stands at the foot.

## Its pieces

`ClayDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` or any widget, drawn at the place's icon size in its text colour.
- `required Widget label`: Its name.
- `Widget? selectedIcon`: Its glyph while it is the current place; null, `icon`.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ClaySidebar(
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
