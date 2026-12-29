# Menu: `GlossMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`GlossSelect`](select.md) for an answer in a form.
- [`showGlossActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`GlossPopover`](popover.md) for a note or a control of another kind.

## How it is made

`GlossMenu(…)`

- `required List<GlossMenuItem> items`: The commands available in the menu. `checked` marks the one in force.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the menu trigger.
- `String? semanticLabel`: Names the open menu.
- `bool alignEnd = false`: Aligns the menu to the trigger’s reading end.

## Its pieces

`GlossMenuItem(…)`

- `required Widget label`: What the row says.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? leading`: Custom leading adornment.
- `required VoidCallback? onPressed`: What it does; the menu closes first.
- `Widget? icon`: Its glyph, before its text: an `Icon` (sized and coloured by the row), an SVG, a painted mark.
- `bool? checked`: Whether it is the choice in force: its text in jade with a tick at its end, as a select's chosen row, and a screen reader says so.
- `String? shortcut`: The keys that do it too, written at the row's end (⌘D).
- `bool isDestructiveAction = false`: Whether it destroys something: its text takes the danger text colour.

Used with it: [`GlossButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            GlossMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            GlossButton(onPressed: toggle, child: Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
