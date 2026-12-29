# Bottom navigation bar: `LacquerNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`LacquerNavigationRail`](navigation-rail.md) on a wider window.
- [`LacquerScaffold`](navigation-drawer.md) for more places than fit.
- [`LacquerTabBar`](tabs.md) for the sections of one page.

## How it is made

`LacquerNavigationBar(…)`

- `required List<LacquerDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.

## Its pieces

`LacquerDestination(…)`

- `required Widget icon`: Its glyph.
- `required Widget label`: Its name: a `Text` is what a screen reader says for it; any other widget speaks for itself.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    LacquerDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    LacquerDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      LacquerNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
