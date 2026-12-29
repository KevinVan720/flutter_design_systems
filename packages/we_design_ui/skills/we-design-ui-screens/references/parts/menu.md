# Menu: `WeMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`WeSelect`](select.md) for an answer in a form.
- [`showWeActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`WePopover`](popover.md) for a note or a control of another kind.

## How it is made

`WeMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Draws what opens it.
- `String? semanticLabel`: What a screen reader calls the menu.
- `bool alignEnd = false`: Whether it ends where its button ends, as at the end of a page or a row, and does not begin where that begins.

Used with it: [`WeButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            WeMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) =>
            WeButton(onPressed: anchor.toggle, child: const Text('Sort files')),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
