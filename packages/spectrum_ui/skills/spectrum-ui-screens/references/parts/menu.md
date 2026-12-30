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

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A line under the label that says more.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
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
