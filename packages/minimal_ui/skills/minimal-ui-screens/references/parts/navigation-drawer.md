# Navigation drawer: `MinimalNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`MinimalNavigationRail`](navigation-rail.md) for a few places with short names.
- [`MinimalNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`MinimalTreeView`](tree-view.md) for folders within folders.

## How it is made

`MinimalNavigationDrawer(…)`

- `required List<MinimalNavigationSection> sections`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands over the sections: a workspace, a wordmark.
- `Widget? footer`: What stands under them: an account, settings.
- `double width = 248`: Its width.

## Its pieces

`MinimalNavigationSection(…)`

- `Widget? title`: What the group is; null for an untitled group.
- `required List<MinimalNavItem> destinations`: Its destinations, top to bottom.

Used with it: [`MinimalNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MinimalNavigationDrawer(
              sections: const [
                MinimalNavigationSection(destinations: destinations),
              ],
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
