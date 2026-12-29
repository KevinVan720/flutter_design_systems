# Menu: `BacklitMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`BacklitSelect`](select.md) for an answer in a form.
- [`showBacklitActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`BacklitPopover`](popover.md) for a note or a control of another kind.

## How it is made

`BacklitMenu(…)`

- `required List<RawMenuEntry> entries`: The items: each a `BacklitMenuEntry` with a label and `onPressed`, an optional icon, shortcut and `children` for a submenu.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the menu.
- `String? semanticLabel`: Names the menu for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.

Used with it: [`BacklitButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Reopen the menu and choose Name to switch back.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            BacklitMenuEntry(
              label: sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => BacklitButton(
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
