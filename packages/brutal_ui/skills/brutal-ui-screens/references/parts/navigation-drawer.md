# Navigation drawer: `BrutalSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`BrutalNavigationRail`](navigation-rail.md) for a few places with short names.
- [`BrutalNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`BrutalTree`](tree-view.md) for folders within folders.

## How it is made

`BrutalSideNavigation(…)`

- `required List<BrutalDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands in the top cell: the app's name.
- `Widget? footer`: What stands at the foot: the account.

## Its pieces

`BrutalDestination(…)`

- `required Widget icon`: Its glyph (usually an `Icon`), drawn at the cell's icon size in its text colour, as Flutter's `NavigationDestination.icon` is.
- `Widget? selectedIcon`: Its glyph while chosen; null, `icon`.
- `required Widget label`: Its name.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrutalSideNavigation(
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
