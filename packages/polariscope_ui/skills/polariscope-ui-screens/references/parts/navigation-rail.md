# Navigation rail: `PolariscopeNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`PolariscopeNavigationBar`](navigation-bar.md) on a phone.
- [`PolariscopeScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`PolariscopeNavigationRail(…)`

- `required List<PolariscopeDestination> destinations`: The places, each a glyph and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int>? onDestinationSelected`: Receives the chosen place's index.
- `bool extended = false`: Whether labels stand beside the glyphs: the sidebar.
- `Widget? header`: Above the places.
- `Widget? action`: A key above the places, such as a floating action button.
- `Widget? footer`: At the foot of the rail.

Used with it: [`PolariscopeDestination`](page.md), [`PolariscopeIcon`](plastic.md).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.home),
      label: 'Home',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PolariscopeNavigationRail(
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
