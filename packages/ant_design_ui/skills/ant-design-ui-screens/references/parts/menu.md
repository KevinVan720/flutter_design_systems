# Menu: `AntDropdown`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`AntSelect`](select.md) for an answer in a form.
- [`showAntActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`AntPopover`](popover.md) for a note or a control of another kind.

## How it is made

`AntDropdown(…)`

- `required List<AntDropdownItem> items`: The rows, in order. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Draws what opens it.
- `bool alignEnd = false`: Whether its end stands under the end of what opened it, for a button at the end of a row.
- `String? semanticLabel`: What a screen reader calls the list.

## Its pieces

`AntDropdownItem(…)`

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A second line below the label.
- `Widget? icon`
- `String? extra`
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool danger = false`
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes when the action is chosen.

`AntDropdownItem.header(…)`: A title above some actions. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

`AntDropdownItem.divider(…)`: A line between two groups of actions. Without `label`, `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

Used with it: [`AntButton`](icon-button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntDropdown(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            AntDropdownItem(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => AntButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
