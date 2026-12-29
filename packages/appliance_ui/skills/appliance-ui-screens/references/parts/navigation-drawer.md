# Navigation drawer: `ApplianceSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ApplianceNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ApplianceNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`ApplianceTree`](tree-view.md) for folders within folders.

## How it is made

`ApplianceSideNavigation(…)`

- `required List<ApplianceDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands at its top, on the top bar's title line.
- `Widget? footer`: What stands at its foot.
- `String? legend`: A caps legend printed over the places.

## Its pieces

`ApplianceDestination(…)`

- `required Widget icon`: Its glyph: an `Icon`, an SVG or a mark of the app's own, which the key sizes and colours through `IconTheme`.
- `Widget? selectedIcon`: Its glyph while it is the current place; null: `icon`.
- `required Widget label`: Its name: a `Text` in the key's print (said to a screen reader, and measured for the keys' width), or any widget as given.
- `String? badge`: A short figure beside it (a basket's count), in a small display window; null: none.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApplianceSideNavigation(
              destinations: destinations,
              selectedIndex: selected,
              onSelected: (next) => setState(() => selected = next),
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
