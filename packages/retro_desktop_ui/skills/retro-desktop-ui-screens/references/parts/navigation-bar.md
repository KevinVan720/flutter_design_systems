# Bottom navigation bar: `RetroDesktopNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`RetroDesktopNavigationRail`](navigation-rail.md) on a wider window.
- [`RetroDesktopNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`RetroDesktopTabBar`](tabs.md) for the sections of one page.

## How it is made

`RetroDesktopNavigationBar(…)`

- `required List<RetroDesktopNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `RetroDesktopAppAction? action`: The app's one act, a square button in the middle of the strip.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.

## Its pieces

`RetroDesktopAppAction(…)`

- `required Widget icon`: Its glyph.
- `required String label`: Its name, to a screen reader and in its tooltip.
- `required VoidCallback onPressed`: Called when it is pressed.
- `bool accent = false`: Whether its glyph wears the highlight (the app's standing invitation).

Used with it: [`RetroDesktopNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      RetroDesktopNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
