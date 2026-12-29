# Navigation drawer: `CarbonSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`CarbonNavigationRail`](navigation-rail.md) for a few places with short names.
- [`CarbonNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`CarbonTree`](tree-view.md) for folders within folders.

## How it is made

`CarbonSideNavigation(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `Widget? header`: What sits above the destinations: the app's name, one line. Its text uses `CarbonTextTheme.headingCompact01` unless it sets its own style, in a band as tall as a desktop `CarbonAppBar` with its capitals centred, so the name's baseline is the page title's beside it and `Text('Shelf')` is enough.
- `Widget? action`: A key under the header (a screen's main action).
- `Widget? footer`: What sits at the foot of the column.

## Its pieces

`CarbonDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name.
- `String? semanticLabel`: What a screen reader hears for it, where that is more than its `label`: how much is new there, which its `icon` may show.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
    CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CarbonSideNavigation(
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
