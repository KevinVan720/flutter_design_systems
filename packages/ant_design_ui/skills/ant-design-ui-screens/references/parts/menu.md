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

- `required String label`: The item's name: what the item builder paints when `labelWidget` is null, and what type-ahead matches.
- `String? description`: A line under the label that says more.
- `Widget? icon`
- `String? extra`
- `bool? checked`: Its check, for an item that toggles; null: none.
- `List<RawMenuEntry>? children`: Its submenu's items; null: it is a command.
- `bool danger = false`
- `VoidCallback? onPressed`: Runs it, after its menus closed.
- `bool closesMenu = true`: Whether the list closes as the action is chosen.

`AntDropdownItem.header(…)`: The name of the actions under it. Without `description`, `icon`, `extra`, `checked`, `children`, `danger`, `onPressed`, `closesMenu`.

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
