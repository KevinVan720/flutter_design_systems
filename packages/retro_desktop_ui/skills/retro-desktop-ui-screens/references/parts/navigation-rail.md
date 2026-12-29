# Navigation rail: `RetroDesktopNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`RetroDesktopNavigationBar`](navigation-bar.md) on a phone.
- [`RetroDesktopNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`RetroDesktopAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`RetroDesktopNavigationRail(…)`

- `required List<RetroDesktopNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: Optional content above the main items.
- `Widget? footer`: Optional content below the main items.
- `String? semanticLabel`: The visible or accessible name of this part.

Used with it: [`RetroDesktopNavItem`](page.md), [`RetroDesktopSurface`](page.md).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    RetroDesktopNavItem(
      label: 'Home',
      short: 'Home',
      icon: Icon(RetroDesktopGlyphs.folder),
    ),
    RetroDesktopNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(RetroDesktopGlyphs.search),
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: RetroDesktopSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RetroDesktopNavigationRail(
            items: destinations,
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
    ),
  );
}
```
