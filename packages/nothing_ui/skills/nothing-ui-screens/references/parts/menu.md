# Menu: `NothingMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`NothingSelect`](select.md) for an answer in a form.
- [`showNothingActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`NothingPopover`](popover.md) for a note or a control of another kind.

## How it is made

`NothingMenu(…)`

- `required List<RawMenuEntry> entries`: The items. Each `NothingMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of what opens it that it lines up with: its start, or its end where it stands at the end of a row or a page.
- `String? semanticLabel`: The name of the menu, for a screen reader.

Used with it: [`NothingButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            NothingMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => NothingButton(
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
