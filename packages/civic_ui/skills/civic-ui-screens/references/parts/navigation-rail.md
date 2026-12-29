# Navigation rail: `CivicNavigationBar`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`CivicSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`CivicAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`CivicNavigationBar(…)`

- `required List<CivicNavigationDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.

## Its pieces

`CivicNavigationDestination(…)`

- `required Widget icon`: Its glyph, in the `CivicNavigationBar` (the side navigation is words alone).
- `required String label`: Its name, always shown.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? selectedIcon`: Its glyph while it is the current place; null keeps `icon`.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:civic_ui/civic_parts.dart' show CivicRailScope;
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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CivicRailScope(
          child: CivicNavigationBar(
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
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
