# Bottom navigation bar: `WeNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`WeNavigationRail`](navigation-rail.md) on a wider window.
- [`WeNavigationRail`](navigation-drawer.md) for more places than fit.
- [`WeTabBar`](tabs.md) for the sections of one page.

## How it is made

`WeNavigationBar(…)`

- `required List<WeDestination> destinations`: The places, three to five of them.
- `required int selectedIndex`: The open one.
- `required ValueChanged<int>? onDestinationSelected`: Called with the place that is pressed; null turns the bar off.

Used with it: [`WeDestination`](page.md), [`WeIcon`](page.md).

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    WeDestination(icon: WeIcon(WeIcons.home), label: 'Home'),
    WeDestination(icon: WeIcon(WeIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 48),
      WeNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
