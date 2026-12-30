# Navigation rail: `HyperNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) on a phone.
- [`HyperScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`HyperNavigationRail(…)`

- `required List<HyperDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the chosen page.
- `bool extended = false`: Whether to show the labels beside the icons, as a sidebar.
- `Widget? header`: Content above the items.
- `Widget? footer`: Content at the bottom of the rail.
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

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HyperNavigationRail(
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
