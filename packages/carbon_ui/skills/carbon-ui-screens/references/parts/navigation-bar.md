# Bottom navigation bar: `CarbonNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`CarbonNavigationRail`](navigation-rail.md) on a wider window.
- [`CarbonSideNavigation`](navigation-drawer.md) for more places than fit.
- [`CarbonTabBar`](tabs.md) for the sections of one page.

## How it is made

`CarbonNavigationBar(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.

## Its pieces

`CarbonDestination(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name.
- `String? semanticLabel`: What a screen reader hears for it, where that is more than its `label`: how much is new there, which its `icon` may show.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      CarbonNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
