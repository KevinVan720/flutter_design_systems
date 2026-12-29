# Navigation rail: `BrutalNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`BrutalNavigationBar`](navigation-bar.md) on a phone.
- [`BrutalSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`BrutalAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`BrutalNavigationRail(…)`

- `required List<BrutalDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? leading`: What stands over the cells: the app's mark.

## Its pieces

`BrutalDestination(…)`

- `required Widget icon`: Its glyph (usually an `Icon`), drawn at the cell's icon size in its text colour, as Flutter's `NavigationDestination.icon` is.
- `Widget? selectedIcon`: Its glyph while chosen; null, `icon`.
- `required Widget label`: Its name.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrutalNavigationRail(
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
