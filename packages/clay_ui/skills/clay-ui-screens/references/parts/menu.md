# Menu: `ClayMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ClaySelect`](select.md) for an answer in a form.
- [`showClayActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`ClayPopover`](popover.md) for a note or a control of another kind.

## How it is made

`ClayMenu(…)`

- `required List<ClayMenuItem> items`: What it holds. `checked` marks the one in force.
- `required Widget Function(BuildContext, void Function(), bool) builder`: The key that opens it: given the toggle and whether it is open.
- `String? semanticLabel`: What a screen reader calls the menu.
- `bool alignEnd = false`: Whether it lines up with the key's end rather than its start.

## Its pieces

`ClayMenuItem(…)`

- `required Widget label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text: an `Icon` or any widget.
- `bool? checked`: Whether it is the choice in force: its text in the accent's colour with a check at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger text colour.

Used with it: [`ClayButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            ClayMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            ClayButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
