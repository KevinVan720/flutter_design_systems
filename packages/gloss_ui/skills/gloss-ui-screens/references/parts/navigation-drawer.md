# Navigation drawer: `GlossSidebar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`GlossNavigationRail`](navigation-rail.md) for a few places with short names.
- [`GlossNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`GlossTree`](tree-view.md) for folders within folders.

## How it is made

`GlossSidebar(…)`

- `required List<GlossDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: Something above the places: the app's name.
- `Widget? footer`: Something at the panel's foot: the account.

## Its pieces

`GlossDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the sidebar), an SVG, a painted mark.
- `required Widget label`: Its name.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? selectedIcon`: Its glyph while it is the current place; `icon` when null.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: GlossSidebar(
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
