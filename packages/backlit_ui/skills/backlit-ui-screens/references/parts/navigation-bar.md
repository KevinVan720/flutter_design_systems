# Bottom navigation bar: `BacklitNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`BacklitNavigationRail`](navigation-rail.md) on a wider window.
- [`BacklitNavigationRail`](navigation-drawer.md) for more places than fit.
- [`BacklitTabBar`](tabs.md) for the sections of one page.

## How it is made

`BacklitNavigationBar(…)`

- `required List<BacklitDestination> destinations`: The places, each an icon and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int>? onDestinationSelected`: Receives the chosen place's index.

## Its pieces

`BacklitDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: A short count after the name, where the names stand beside the icons.

Used with it: [`BacklitIcon`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Home'),
    BacklitDestination(icon: BacklitIcon(BacklitIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 48),
      BacklitNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
