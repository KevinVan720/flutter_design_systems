# Bottom navigation bar: `MinimalNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`MinimalNavigationRail`](navigation-rail.md) on a wider window.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`MinimalTabBar`](tabs.md) for the sections of one page.

## How it is made

`MinimalNavigationBar(…)`

- `required List<MinimalNavItem> items`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? action`: The trailing square's glyph, or null for a bar of tabs alone.
- `VoidCallback? onAction`: The create square's press; null hides it.
- `String? actionLabel`: What the action does, announced for the icon-only square.
- `bool actionAccent = false`: Accent-fill the square; otherwise it wears the text colour.
- `Key? actionKey`: A key for the create square, for tests to find it.

Used with it: [`MinimalNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MinimalNavItem(Icon(LucideIcons.house), 'Home'),
    MinimalNavItem(Icon(LucideIcons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      MinimalNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
