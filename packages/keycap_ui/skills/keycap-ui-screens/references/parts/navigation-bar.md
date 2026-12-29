# Bottom navigation bar: `KeycapNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`KeycapNavigationRail`](navigation-rail.md) on a wider window.
- [`KeycapSideNavigation`](navigation-drawer.md) for more places than fit.
- [`KeycapTabBar`](tabs.md) for the sections of one page.

## How it is made

`KeycapNavigationBar(…)`

- `required List<KeycapDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `double? maxTextScale = 1.3`: The most the reader's text size grows the places' names: past it a name prints smaller inside its key.

## Its pieces

`KeycapDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the side column), an SVG, a painted mark.
- `required Widget label`: Its name: a `Text`, or any widget laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.

## Switch destinations

Choose Search and then Home. The page content changes with the selected destination.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      KeycapNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
