# Menu: `ExpressiveMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ExpressiveSelect`](select.md) for an answer in a form.
- [`ExpressivePopover`](popover.md) for a note or a control of another kind.

## How it is made

`ExpressiveMenu(…)`

- `List<ExpressiveMenuGroup>? groups`: The menu's groups.
- `List<ExpressiveMenuEntry>? entries`: Commands shown in display order.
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

`ExpressiveMenuItem(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: What a tap does, after the menu closes.
- `Widget? icon`: A leading glyph.
- `Widget? supportingText`: A second line under the label.
- `Widget? trailingText`: Trailing text: a keyboard shortcut (`MenuDefaults .DropdownMenuItemTrailingLabel`).
- `Widget? trailingIcon`: A trailing glyph (ignored when `trailingText` is set).
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): in a standard menu its label and icons take the `error` role, as Compose's `MenuDefaults.itemColors(textColor = error)` sets a loss.

`ExpressiveMenuPosition`: `below`, `above`, `start`, `end`

`ExpressiveMenuTrigger`: `tap`, `longPress`

Used with it: [`ExpressiveFilledButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Reopen the menu and choose Name to switch back.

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
            ExpressiveMenuItem(
              Text(sort),
              onPressed: () => setState(() => order = sort),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
