# Menu: `AuroraMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`AuroraSelect`](select.md) for an answer in a form.
- [`showAuroraActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`AuroraPopover`](popover.md) for a note or a control of another kind.

## How it is made

`AuroraMenu(…)`

- `required List<RawMenuEntry> entries`: The items. Each `AuroraMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `String? semanticLabel`: The name of the menu, for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.

Used with it: [`AuroraButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            AuroraMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => AuroraButton(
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
