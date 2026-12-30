# Menu: `TermMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`TermSelect`](select.md) for an answer in a form.
- [`showTermActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`TermPopover`](popover.md) for a note or a control of another kind.

## How it is made

`TermMenu(…)`

- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the open button.
- `required List<TermMenuItem> items`: Commands shown inside the menu. `checked` marks the one in force.
- `int cols = 28`: Its width, in cells.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which side of the button it is aligned with.
- `String? semanticLabel`: Names the menu.

## Its pieces

`TermMenuItem(…)`

- `required Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? leading`: The icon before its label.
- `bool? checked`: Whether it is the chosen one; null for an entry that isn't a choice.
- `String? shortcut`: A shortcut that is shown at its end.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

Used with it: [`TermButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermMenu(
        semanticLabel: 'Sort files',
        anchorBuilder: (_, a) =>
            TermButton(label: Text('Sort files'), onPressed: a.toggle),
        items: [
          for (final sort in ['Name', 'Date'])
            TermMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
