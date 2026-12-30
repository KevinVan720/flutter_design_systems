# Navigation drawer: `HyperNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`HyperTree`](tree-view.md) for folders within folders.

## How it is made

`HyperNavigationRail(…)`

- `required List<HyperDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the chosen page.
- `bool extended = false`: Set to true to show the labels beside the icons.
- `Widget? header`: The app's name, above the items.
- `Widget? footer`: Content at the bottom of the drawer.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperDestination(…)`

- `required Widget icon`: Its icon: a filled one.
- `required String label`: Its name.
- `String? badge`: A short count: on the icon in the bar, after the name in the list.
- `String? badgeLabel`: What a screen reader says for `badge`: "3 unread" for a 3.

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
    HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 260,
              child: HyperNavigationRail(
                extended: true,
                destinations: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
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
