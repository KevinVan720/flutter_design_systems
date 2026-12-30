# Navigation rail: `GlossNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`GlossNavigationBar`](navigation-bar.md) on a phone.
- [`GlossSidebar`](navigation-drawer.md) for more places, or longer names.
- [`GlossAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`GlossNavigationRail(…)`

- `required List<GlossDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? leading`: Something above the destinations, such as a logo.

## Its pieces

`GlossDestination(…)`

- `required Widget icon`: The icon; an `Icon` takes the bar's size and colour.
- `required Widget label`: Its name.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? selectedIcon`: The icon while it is selected; `icon` when null.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    GlossDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    GlossDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlossNavigationRail(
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
