# Navigation drawer: `CivicSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`CivicNavigationBar`](navigation-rail.md) for a few places with short names.
- [`CivicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`CivicTree`](tree-view.md) for folders within folders.

## How it is made

`CivicSideNavigation(…)`

- `required List<CivicNavigationDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands above the places.
- `Widget? footer`: What stands below them.

## Its pieces

`CivicNavigationDestination(…)`

- `required Widget icon`: Its glyph, in the `CivicNavigationBar` (the side navigation is words alone).
- `required String label`: Its name, always shown.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? selectedIcon`: Its glyph while it is the current place; null keeps `icon`.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    CivicNavigationDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CivicSideNavigation(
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
