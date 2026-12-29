# Menu: `RetroDesktopMenuAnchor`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`RetroDesktopSelect`](select.md) for an answer in a form.
- [`showRetroDesktopActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`RetroDesktopPopover`](popover.md) for a note or a control of another kind.

## How it is made

`RetroDesktopMenuAnchor<T>(…)`

- `required List<RetroDesktopMenuItem<T>> items`: Typed values and visible names. `selected` marks the one in force.
- `required Widget Function(BuildContext, void Function()?) builder`: Builds the trigger around the supplied open callback.
- `ValueChanged<T>? onSelected`: Receives the chosen sort order.

## Its pieces

`RetroDesktopMenuItem<T>(value, label, …)`

- `T value`: The current value to display or edit.
- `String label`: The visible or accessible name of this part.
- `Widget? icon`: The glyph shown with the content.
- `bool enabled = true`: Whether the part accepts user interaction.
- `bool selected = false`: Whether the part represents the current selection.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopMenuAnchor<String>(
          items: [
            for (final sort in ['Name', 'Date'])
              RetroDesktopMenuItem(sort, sort, selected: order == sort),
          ],
          builder: (_, open) =>
              RetroDesktopButton(Text('Sort files'), onPressed: open),
          onSelected: (sort) => setState(() => order = sort),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}
```
