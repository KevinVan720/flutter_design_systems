# Bottom navigation bar: `SketchNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`SketchNavigationRail`](navigation-rail.md) on a wider window.
- [`SketchSideNavigation`](navigation-drawer.md) for more places than fit.
- [`SketchTabBar`](tabs.md) for the sections of one page.

## How it is made

`SketchNavigationBar(…)`

- `required List<SketchDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.

Used with it: [`SketchDestination`](page.md), [`SketchIcon`](drawn-by-hand.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Home'),
    SketchDestination(icon: SketchIcon(SketchIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      SketchNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
