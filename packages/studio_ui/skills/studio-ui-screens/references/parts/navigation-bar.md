# Bottom navigation bar: `StudioNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`StudioNavigationRail`](navigation-rail.md) on a wider window.
- [`StudioSideNavigation`](navigation-drawer.md) for more places than fit.
- [`StudioTabBar`](tabs.md) for the sections of one page.

## How it is made

`StudioNavigationBar(…)`

- `required List<StudioDestination> destinations`: The destinations in reading order.
- `required int selectedIndex`: Zero-based index of the visible page.
- `required ValueChanged<int> onDestinationSelected`: Receives the index of the chosen destination.

Used with it: [`StudioDestination`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:studio_ui/studio_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    StudioDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      StudioNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
