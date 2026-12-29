# Navigation rail: `ApplianceNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`ApplianceNavigationBar`](navigation-bar.md) on a phone.
- [`ApplianceSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`ApplianceScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`ApplianceNavigationRail(…)`

- `required List<ApplianceDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onSelected`: Receives the index of the chosen destination.
- `Widget? leading`: What stands at its top.

## Its pieces

`ApplianceDestination(…)`

- `required Widget icon`: Its glyph: an `Icon`, an SVG or a mark of the app's own, which the key sizes and colours through `IconTheme`.
- `Widget? selectedIcon`: Its glyph while it is the current place; null: `icon`.
- `required Widget label`: Its name: a `Text` in the key's print (said to a screen reader, and measured for the keys' width), or any widget as given.
- `String? badge`: A short figure beside it (a basket's count), in a small display window; null: none.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplianceNavigationRail(
          destinations: destinations,
          selectedIndex: selected,
          onSelected: (next) => setState(() => selected = next),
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
