# Menu: `showNeumorphicMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`NeumorphicSelect`](select.md) for an answer in a form.
- [`showNeumorphicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`NeumorphicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`showNeumorphicMenu<T>(context, …)` gives `Future<T?>`: Opens a menu beside a screen-coordinate anchor and returns the selected value.

- `BuildContext context`
- `required Rect anchor`: Global bounds of the button that opened the menu.
- `required List<NeumorphicMenuItem<T>> items`: Typed commands with visible names. `selected` marks the one in force.
- `double? width`: Requested width of the menu.
- `bool matchWidth = false`
- `RawPopoverAlign align = RawPopoverAlign.start`
- `bool useRootNavigator = true`
- `String? label`: Accessible name for the menu.
- `String? closeLabel`
- `double? textStart`

## Its pieces

`NeumorphicMenuItem<T>(value, …)`

- `T value`: The value returned when this entry is selected.
- `required Widget? label`: The text identifying this item or control.
- `Widget? icon`: The glyph displayed with the content.
- `Widget? note`: Supporting text displayed with the primary content.
- `bool enabled = true`: Whether the control accepts user interaction.
- `bool selected = false`: Whether this item is selected.
- `bool danger = false`: Whether this entry represents a destructive action: its text and glyph are in the danger colour, and one without a glyph has the warning mark.

`NeumorphicMenuItem<T>.divider(…)`: Creates a divider between two choices. Without `value`, `label`, `icon`, `note`, `enabled`, `selected`, `danger`.

Used with it: [`NeumorphicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      Builder(
        builder: (anchor) => NeumorphicButton(
          child: Text('Sort files'),
          onPressed: () async {
            final box = anchor.findRenderObject()! as RenderBox;
            final sort = await showNeumorphicMenu<String>(
              anchor,
              anchor: box.localToGlobal(Offset.zero) & box.size,
              label: 'Sort files',
              items: [
                for (final sort in ['Name', 'Date'])
                  NeumorphicMenuItem(
                    sort,
                    label: Text(sort),
                    selected: order == sort,
                  ),
              ],
            );
            if (mounted && sort != null) setState(() => order = sort);
          },
        ),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
