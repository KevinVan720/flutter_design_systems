# Bottom navigation bar: `ClayNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ClayNavigationRail`](navigation-rail.md) on a wider window.
- [`ClaySidebar`](navigation-drawer.md) for more places than fit.
- [`ClayTabBar`](tabs.md) for the sections of one page.

## How it is made

`ClayNavigationBar(…)`

- `required List<ClayDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `Widget? action`: A key at the dock's end.

## Its pieces

`ClayDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` or any widget, drawn at the place's icon size in its text colour.
- `required Widget label`: Its name.
- `Widget? selectedIcon`: Its glyph while it is the current place; null, `icon`.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ClayNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
