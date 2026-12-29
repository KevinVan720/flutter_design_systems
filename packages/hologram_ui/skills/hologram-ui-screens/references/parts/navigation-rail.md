# Navigation rail: `HologramNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) on a phone.
- [`HologramScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`HologramNavigationRail(…)`

- `required List<HologramDestination> destinations`: The places: `HologramDestination`s, each a glyph and a name.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `bool extended = false`: Whether the places are rows of glyph and name, in a sidebar.
- `Widget? header`: The sidebar's header: the app's name, one line.
- `Widget? action`: A key over the places: the screen's main action.
- `Widget? footer`: The sidebar's foot.

## Its pieces

`HologramDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, also what a screen reader says unless `semanticLabel` is given.
- `String? semanticLabel`: What a screen reader says for it, where the icon says more than the name does: "Today, 3 questions" for one with a badge.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    height: 280,
    child: Row(
      children: [
        HologramNavigationRail(
          extended: false,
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
