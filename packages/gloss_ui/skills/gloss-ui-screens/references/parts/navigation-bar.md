# Bottom navigation bar: `GlossNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`GlossNavigationRail`](navigation-rail.md) on a wider window.
- [`GlossSidebar`](navigation-drawer.md) for more places than fit.
- [`GlossTabBar`](tabs.md) for the sections of one page.

## How it is made

`GlossNavigationBar(…)`

- `required List<GlossDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? action`: The app's one act, a gel bead standing in the bar's last cell, in reach of the thumb.

## Its pieces

`GlossDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the sidebar), an SVG, a painted mark.
- `required Widget label`: Its name.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? selectedIcon`: Its glyph while it is the current place; `icon` when null.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      GlossNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
