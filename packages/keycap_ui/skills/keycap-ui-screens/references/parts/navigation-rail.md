# Navigation rail: `KeycapNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`KeycapNavigationBar`](navigation-bar.md) on a phone.
- [`KeycapSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`KeycapScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`KeycapNavigationRail(…)`

- `required List<KeycapDestination> destinations`: The destinations.
- `required int selectedIndex`: The current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the place chosen.
- `Widget? action`: A key over the places (a screen's main action).
- `double? maxTextScale = 1.3`: The most the reader's text size grows the places' names: past it a name prints smaller inside its key.

## Its pieces

`KeycapDestination(…)`

- `required Widget icon`: Its glyph: an `Icon` (sized and coloured by the bar, the rail or the side column), an SVG, a painted mark.
- `required Widget label`: Its name: a `Text`, or any widget laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeycapNavigationRail(
          destinations: destinations,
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
  );
}
```
