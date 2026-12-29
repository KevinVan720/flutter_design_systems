# Menu: `StudioMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`StudioSelect`](select.md) for an answer in a form.
- [`showStudioActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`StudioPopover`](popover.md) for a note or a control of another kind.

## How it is made

`StudioMenu(…)`

- `required List<StudioMenuItem> items`: The commands available in the menu. `checked` marks the one in force.
- `required Widget Function(BuildContext, void Function(), bool) builder`: Builds the menu trigger.
- `String? semanticLabel`: Names the open menu.
- `bool alignEnd = false`: Aligns the menu to the trigger’s reading end.

## Its pieces

`StudioMenuItem(…)`

- `required Widget label`: Its words: a `Text`, or your own widget.
- `required VoidCallback? onPressed`: What it does; null disables it.
- `Widget? icon`: A glyph before its text.
- `String? semanticLabel`: What a screen reader says and typing finds; null: the text of `label`.
- `bool? checked`: Whether it is the choice in force: a lamp at the row's end, lit where it is and dark where it is not, as in a select's list, and a screen reader says so.
- `String? shortcut`: The keys that do it too, printed at its end (`⌘ R`).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.

Used with it: [`StudioButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioMenu(
        semanticLabel: 'Sort files',
        items: [
          for (final sort in ['Name', 'Date'])
            StudioMenuItem(
              label: Text(sort),
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, toggle, open) =>
            StudioButton(Text('Sort files'), onPressed: toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
