# Menu: `ExpressiveMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ExpressiveSelect`](select.md) for an answer in a form.
- [`ExpressivePopover`](popover.md) for a note or a control of another kind.

## How it is made

`ExpressiveMenu(…)`

- `List<ExpressiveMenuGroup>? groups`: The menu's groups.
- `List<ExpressiveMenuEntry>? entries`: Commands shown in display order. An `ExpressiveMenuRadioItem` is a choice, and `selected` marks the one in force.
- `Widget? child`: The anchor, opening the menu on `trigger`.
- `Widget Function(BuildContext, ExpressiveMenuController)? builder`: Builds a trigger with the menu controller.
- `ExpressiveMenuTrigger trigger = ExpressiveMenuTrigger.tap`: What opens the menu from `child`.
- `bool vibrant = false`: Whether the menu wears the vibrant colours (a hero).
- `ExpressiveMenuPosition position = ExpressiveMenuPosition.below`: Where the menu opens against the anchor.
- `String? label`: Names the menu.
- `ExpressiveMenuController? controller`: Opens and closes the menu from the app.
- `bool matchAnchorWidth = false`: Matches the panel to the trigger width.
- `double? maxHeight`: The tallest the menu grows before it scrolls (the window's margins bound it too); null for no limit of its own.
- `double? textStart`: Where every item's text starts, from the menu's start edge, and an item's icon centred 28dp before them, as a text field draws its leading icon: a select's or a combobox's list puts its options' text where its field's value starts (Flutter's `DropdownMenu` does).
- `bool modal = true`: Whether the menu is a modal popup — over a barrier, taking focus, as `DropdownMenu` is.

## Its pieces

`ExpressiveMenuController()`

`ExpressiveMenuGroup(entries, …)`

- `List<ExpressiveMenuEntry> entries`: The group's items, in order.
- `Widget? label`: The group's label.

`ExpressiveMenuPosition`: `below`, `above`, `start`, `end`

`ExpressiveMenuRadioItem(label, …)`

- `Widget label`: The item's label.
- `required bool selected`: Whether this is the chosen one.
- `required VoidCallback? onSelected`: Told when the item is tapped; disabled when null.
- `Widget? icon`: The leading glyph (filled when selected unless `selectedIcon` is set).
- `Widget? selectedIcon`: The leading glyph when selected; the check when neither it nor `icon` is set.
- `Widget? supportingText`: A second line under the label.
- `Widget? trailingText`: Text at the end of the item, such as a shortcut.
- `bool closesMenu = true`: Whether a tap closes the menu.
- `bool check = true`: Whether a chosen item with neither `icon` nor `selectedIcon` shows the check before its text.

`ExpressiveMenuTrigger`: `tap`, `longPress`

Used with it: [`ExpressiveFilledButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveMenu(
        label: 'Sort files',
        builder: (_, menu) => ExpressiveFilledButton(
          onPressed: menu.toggle,
          child: Text('Sort files'),
        ),
        entries: [
          for (final sort in ['Name', 'Date'])
            ExpressiveMenuRadioItem(
              Text(sort),
              selected: order == sort,
              onSelected: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
