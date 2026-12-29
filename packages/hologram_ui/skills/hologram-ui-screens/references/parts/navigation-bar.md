# Bottom navigation bar: `HologramNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`HologramNavigationRail`](navigation-rail.md) on a wider window.
- [`HologramNavigationRail`](navigation-drawer.md) for more places than fit.
- [`HologramTabs`](tabs.md) for the sections of one page.

## How it is made

`HologramNavigationBar(…)`

- `required List<HologramDestination> destinations`: The places: `HologramDestination`s, each a glyph and a name.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.

## Its pieces

`HologramDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, also what a screen reader says unless `semanticLabel` is given.
- `String? semanticLabel`: What a screen reader says for it, where the icon says more than the name does: "Today, 3 questions" for one with a badge.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => SizedBox(
    height: 168,
    child: Column(
      children: [
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
        HologramNavigationBar(
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
      ],
    ),
  );
}
```
