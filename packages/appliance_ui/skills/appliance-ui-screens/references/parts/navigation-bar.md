# Bottom navigation bar: `ApplianceNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ApplianceNavigationRail`](navigation-rail.md) on a wider window.
- [`ApplianceSideNavigation`](navigation-drawer.md) for more places than fit.
- [`ApplianceTabBar`](tabs.md) for the sections of one page.

## How it is made

`ApplianceNavigationBar(…)`

- `required List<ApplianceDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onSelected`: Receives the index of the chosen destination.
- `Widget? trailing`: What stands at the strip's end, after the places (the app's act).

## Its pieces

`ApplianceDestination(…)`

- `required Widget icon`: Its glyph: an `Icon`, an SVG or a mark of the app's own, which the key sizes and colours through `IconTheme`.
- `Widget? selectedIcon`: Its glyph while it is the current place; null: `icon`.
- `required Widget label`: Its name: a `Text` in the key's print (said to a screen reader, and measured for the keys' width), or any widget as given.
- `String? badge`: A short figure beside it (a basket's count), in a small display window; null: none.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ApplianceDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ApplianceNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
