# Navigation drawer: `KeycapSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`KeycapNavigationRail`](navigation-rail.md) for a few places with short names.
- [`KeycapNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`KeycapTree`](tree-view.md) for folders within folders.

## How it is made

`KeycapSideNavigation(…)`

- `required List<KeycapDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `Widget? header`: What stands over the places (the app's name).
- `Widget? action`: A key under the header (a screen's main action).
- `Widget? footer`: What stands at the column's foot.

## Its pieces

`KeycapDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the side column), an SVG, a painted mark.
- `required Widget label`: Its name: a `Text`, or any widget laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: KeycapSideNavigation(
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
