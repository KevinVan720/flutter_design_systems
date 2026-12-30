# Navigation rail: `AntSider`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`AntTabBar`](navigation-bar.md) on a phone.
- [`AntLayout`](app-shell.md) to change between them as the window changes.

## How it is made

`AntSider(…)`

- `bool collapsed = false`: Whether it is drawn in.
- `ValueChanged<bool>? onCollapsed`: Called with whether it is to be drawn in: a bar at its foot when given.
- `double width = 200`: The width.
- `double collapsedWidth = 80`: How wide it is drawn in.
- `bool? dark`: Whether its words are white, in a light app too. When null, its ground says it.
- `Widget? header`: What stands over the menu and does not scroll: the app's sign.
- `Widget? footer`: What stands under the menu and does not scroll.
- `String? semanticLabel`: The name of the button at the bottom for a screen reader; in the app's language when null.
- `required Widget child`: The menu.

## Its pieces

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

`AntMenuItem<T>(…)`

- `required T? value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? extra`: What is at the end of the row, usually a number.
- `bool danger = false`: Whether the item is destructive, such as deleting.
- `bool enabled = true`: Whether it can be selected.
- `List<AntMenuItem<T>>? children`: The items in the submenu or the group.

`AntMenuItem<T>.group(…)`: A title above `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

Used with it: [`AntMenu`](page.md).

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  String selected = 'Home';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 720),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AntSider(
          collapsed: true,
          child: AntMenu<String>(
            collapsed: true,
            value: selected,
            onChanged: (next) => setState(() => selected = next),
            items: const [
              AntMenuItem(
                value: 'Home',
                label: 'Home',
                icon: AntIcon(AntIcons.homeOutlined),
              ),
              AntMenuItem(
                value: 'Search',
                label: 'Search',
                icon: AntIcon(AntIcons.searchOutlined),
              ),
            ],
          ),
        ),
        Expanded(child: Center(child: Text('$selected page'))),
      ],
    ),
  );
}
```
