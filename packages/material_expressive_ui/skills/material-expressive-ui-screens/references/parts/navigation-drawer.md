# Navigation drawer: `ExpressiveNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ExpressiveNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ExpressiveNavigationBar`](navigation-bar.md) on a phone, for three to five places.

## How it is made

`ExpressiveNavigationDrawer(…)`

- `required List<ExpressiveNavItem> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands above the destinations: a floating action button, a title.

`ExpressiveNavigationDrawer.show(context, …)` gives `Future<int?>`: Raises the drawer modally from the leading edge (`showExpressiveNavigationDrawer`); resolves to the index chosen, or null when it is dismissed.

- `BuildContext context`
- `required List<ExpressiveNavItem> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `Widget? header`
- `bool useRootNavigator = true`

Used with it: [`ExpressiveNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
    ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ExpressiveNavigationDrawer(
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
