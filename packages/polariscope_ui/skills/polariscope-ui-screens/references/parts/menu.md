# Menu: `PolariscopeMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`PolariscopeSelect`](select.md) for an answer in a form.
- [`showPolariscopeActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`PolariscopePopover`](popover.md) for a note or a control of another kind.

## How it is made

`PolariscopeMenu(…)`

- `required List<PolariscopeMenuEntry> entries`: The items: each a `PolariscopeMenuEntry` with a label and `onPressed`, an optional icon, shortcut and `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the anchor; its `RawOverlayAnchor` opens, closes and toggles the menu.
- `String? semanticLabel`: Names the menu for a screen reader.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with what opens it: with its start, its middle or its end.

## Its pieces

`PolariscopeMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: What it draws in place of `label`, which stays its name; null: `label`.
- `VoidCallback? onPressed`: What it does; null with no `children` disables it.
- `List<PolariscopeMenuEntry>? children`: Its submenu.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: The keys that do it too, as words (`Ctrl+S`).
- `bool isDestructiveAction = false`: Whether it destroys something.

`PolariscopeMenuEntry.divider(…)`: A line between groups of items. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.

Used with it: [`PolariscopeButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PolariscopeMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PolariscopeButton(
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
