# Menu: `StreamlineMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`StreamlineSelect`](select.md) for an answer in a form.
- [`showStreamlineActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`StreamlinePopover`](popover.md) for a note or a control of another kind.

## How it is made

`StreamlineMenu(…)`

- `required List<StreamlineMenuEntry> entries`: The items: each a `StreamlineMenuEntry` with a label and `onPressed`, an optional icon, shortcut and `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the menu.
- `RawPopoverAlign align = RawPopoverAlign.start`: The edge of what opens it that it lines up with: its start, or its end where it stands at the end of a row or a page.
- `String? semanticLabel`: Names the menu for a screen reader.

## Its pieces

`StreamlineMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: Its words as a widget, such as a `StreamlineSwap` that changes while the menu is open; a screen reader hears `label`.
- `VoidCallback? onPressed`: Called when chosen; null turns it off.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: A keyboard shortcut shown after the words.
- `bool isDestructiveAction = false`: Whether the action destroys something.
- `List<StreamlineMenuEntry>? children`: A submenu's entries, for a `StreamlineMenuBar` or a `StreamlineContextMenu`; a `StreamlineMenu` opens none.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.

Used with it: [`StreamlineButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            StreamlineMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => StreamlineButton(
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
