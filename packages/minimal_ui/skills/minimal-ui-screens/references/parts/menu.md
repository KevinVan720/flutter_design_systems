# Menu: `MinimalMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`MinimalSelect`](select.md) for an answer in a form.
- [`showMinimalActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`MinimalPopover`](popover.md) for a note or a control of another kind.

## How it is made

`MinimalMenu(…)`

- `required List<MinimalMenuItem> items`: Commands in display order. `selected` marks the one in force.
- `required Widget child`: What opens the menu.
- `MinimalMenuTrigger trigger = MinimalMenuTrigger.tap`: What opens it: a tap or a long press.
- `String? semanticLabel`: Accessible name for the sort action.
- `String? regionLabel`: With `MinimalMenuTrigger.longPress`, what a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: With `MinimalMenuTrigger.longPress`, whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).

`MinimalMenu.button(…)`: A menu on Minimal's own trigger: `icon` alone in the outlined 32 px square, or with `text` a 32 px pill of the glyph and the text; 28 with `small`. Also takes `Widget icon`, `Widget? text`, `bool small = false`. Without `child`, `trigger`, `regionLabel`, `mergeSemantics`.

## Its pieces

`MinimalMenuItem(label, …)`

- `String label`: What it says: the text drawn, heard and found by a letter key.
- `Widget? labelWidget`: A widget drawn in `label`'s place (as Flutter's `DropdownMenuEntry.labelWidget`), in the item's type and colour; `label` stays what a screen reader hears and a letter key finds.
- `VoidCallback? onPressed`: What the item performs once the menu has closed; null disables it.
- `Widget? icon`: A glyph before the label.
- `bool selected = false`: The current choice of a menu that picks one: its text in the full text colour at medium weight and a check at the end, the other items muted.
- `bool isDestructiveAction = false`: The destructive register: the label and glyph in the destructive colour.
- `bool startsGroup = false`: Draw a hairline above this item, opening a new group.
- `MenuSerializableShortcut? shortcut`: The keys that perform it elsewhere, printed as key caps at the end in the platform's order and the reader's words (`⌘ D` on a Mac, `Ctrl D` elsewhere; ui_core's `rawShortcutKeys`): a hint, not a binding.

`MinimalMenuTrigger`: `tap`, `longPress`

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalMenu.button(
        Icon(LucideIcons.arrowUpDown),
        text: Text(order),
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            MinimalMenuItem(
              sort,
              selected: order == sort,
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
