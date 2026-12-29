# Menu: `BrutalMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`BrutalSelect`](select.md) for an answer in a form.
- [`showBrutalActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`BrutalPopover`](popover.md) for a note or a control of another kind.

## How it is made

`BrutalMenu(…)`

- `required List<BrutalMenuItem> items`: The commands available in the menu. `checked` marks the one in force.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the menu trigger.
- `String? semanticLabel`: Names the open menu.
- `bool alignEnd = false`: Aligns the menu to the trigger’s reading end.

## Its pieces

`BrutalMenuItem(…)`

- `required Widget label`: The text.
- `required VoidCallback? onPressed`: What choosing it does; null disables it.
- `Widget? icon`: A glyph before the text.
- `bool? checked`: Whether it is the choice in force, in a menu, a context menu or a menu bar: its text bold with a square mark at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: The keys that run it, shown at the row's end as written (`⌘S`); see `activator`.
- `MenuSerializableShortcut? activator`: The shortcut that runs it, shown at the row's end in the platform's order and the reader's words when there is no `shortcut` (ui_core's `rawShortcutLabel`: `⌘S` on a Mac, `Ctrl+S` elsewhere).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

Used with it: [`BrutalButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            BrutalMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            BrutalButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
