# Menu: `SpectrumMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`SpectrumPicker`](select.md) for an answer in a form.
- [`showSpectrumActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`SpectrumPopover`](popover.md) for a note or a control of another kind.

## How it is made

`SpectrumMenu(…)`

- `required List<SpectrumMenuEntry> entries`: The items. Each `SpectrumMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `SpectrumSize size = SpectrumSize.m`: How large its rows are.
- `bool alignEnd = false`: Whether its end stands under the end of what opened it, for a button at the end of a row.
- `String? semanticLabel`: The name of the menu, for a screen reader.

## Its pieces

`SpectrumMenuEntry(…)`

- `required String label`: The item's name: what the item builder paints when `labelWidget` is null, and what type-ahead matches.
- `String? description`: A line under the label that says more.
- `Widget? leading`: What the item builder paints before the label (an icon); null: none.
- `String? shortcut`: Its key, for the item builder to show ("Ctrl+S").
- `bool? checked`: Its check, for an item that toggles; null: none.
- `List<RawMenuEntry>? children`: Its submenu's items; null: it is a command.
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): the design system paints it in its destructive tone, as Cupertino's context menu and dialog actions paint theirs.
- `VoidCallback? onPressed`: Runs it, after its menus closed.
- `bool closesMenu = true`: Whether the menu closes as the action is chosen.

`SpectrumMenuEntry.header(…)`: The name of the actions under it. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            SpectrumMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => SpectrumButton(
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
