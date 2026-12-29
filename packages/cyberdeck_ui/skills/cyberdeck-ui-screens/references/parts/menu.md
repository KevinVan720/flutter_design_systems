# Menu: `CyberdeckMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`CyberdeckSelect`](select.md) for an answer in a form.
- [`showCyberdeckActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`CyberdeckPopover`](popover.md) for a note or a control of another kind.

## How it is made

`CyberdeckMenu(…)`

- `required List<CyberdeckMenuItem> items`: Menu entries. `checked` marks the one in force.
- `required RawOverlayAnchorBuilder anchorBuilder`: Builds the button or widget that toggles the menu.
- `MenuController? controller`: Optional controller.
- `RawPopoverPlacement placement`: Placement relative to the anchor.
- `String? semanticLabel`: Semantic label for the popup menu.

## Its pieces

`CyberdeckMenuItem(…)`

- `required Widget label`: What it does: any widget, set in the menu's body style.
- `String? semanticLabel`: What a screen reader calls it: `label`'s words when null.
- `VoidCallback? onPressed`: Action invoked when selected; null disables the item.
- `Widget? icon`: A leading icon, any widget, sized and coloured by the row's `IconTheme`.
- `bool? checked`: Whether it is the choice in force: a check at the row's end, before the keys, and a screen reader says so.
- `Widget? shortcut`: Optional keyboard shortcut hint (e.g.
- `bool isDestructiveAction = false`: Whether the item represents a destructive action.

Used with it: [`CyberdeckButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
      CyberdeckMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            CyberdeckMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        anchorBuilder: (_, anchor) => CyberdeckButton(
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
