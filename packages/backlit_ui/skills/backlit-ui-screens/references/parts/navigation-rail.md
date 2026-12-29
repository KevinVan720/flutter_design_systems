# Navigation rail: `BacklitNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`BacklitNavigationBar`](navigation-bar.md) on a phone.
- [`BacklitScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`BacklitNavigationRail(…)`

- `required List<BacklitDestination> destinations`: The places, each an icon and a label.
- `required int selectedIndex`: The place shown.
- `required ValueChanged<int>? onDestinationSelected`: Receives the chosen place's index.
- `bool extended = false`: Whether labels stand beside the icons: the sidebar.
- `Widget? header`: Above the places.
- `Widget? footer`: At the foot of the rail.

## Its pieces

`BacklitDestination(…)`

- `required Widget icon`: Its icon.
- `required String label`: Its name.
- `String? badge`: A short count after the name, where the names stand beside the icons.

Used with it: [`BacklitIcon`](page.md).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 28, top: 28),
          child: BacklitNavigationRail(
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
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
