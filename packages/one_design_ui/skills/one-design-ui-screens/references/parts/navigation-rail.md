# Navigation rail: `OneNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`OneNavigationBar`](navigation-bar.md) on a phone.
- [`OneScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`OneNavigationRail(…)`

- `required List<OneDestination> destinations`: The pages to switch between, each with an icon and a label.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the chosen page.
- `bool extended = false`: Whether to show the labels beside the icons, as a sidebar.
- `Widget? header`: Content above the items.
- `Widget? footer`: Content at the bottom of the rail.
- `String? semanticLabel`: Its name for a screen reader.

Used with it: [`OneDestination`](page.md), [`OneIcon`](page.md).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
    OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OneNavigationRail(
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
