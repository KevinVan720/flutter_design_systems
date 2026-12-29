# Menu: `LedgerMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`LedgerSelect`](select.md) for an answer in a form.
- [`LedgerActionSheet.show`](action-sheet.md) for the commands on one item on a phone.
- [`LedgerPopover`](popover.md) for a note or a control of another kind.

## How it is made

`LedgerMenu<T>(…)`

- `required List<LedgerMenuItem<T>> items`: The menu rows, including their labels and callbacks.
- `T? value`: The chosen item's value; null (or one no item has) checks none, and the menu keeps no place for the check then.
- `ValueChanged<T>? onChanged`: Called with the value of the item pressed, the chosen one's too (a menu closes on any choice); null leaves the menu inert.
- `Widget? head`: Optional heading set above the rows.
- `String? semanticLabel`: Names the list of commands.

## Its pieces

`LedgerMenuItem<T>(…)`

- `required T value`: What choosing it gives the menu's `onChanged`.
- `required String label`: The item's text.
- `Widget? leading`: A sign before the text.
- `num? amount`: An amount at the item's end, in the mono.
- `bool enabled = true`: Whether it can be chosen; a disabled item stands in the muted text colour.

Used with it: [`LedgerButton`](button.md), [`LedgerSheet`](bottom-sheet.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Reopen the menu and choose Name to switch back.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerButton(
        Text('Sort files'),
        onPressed: () async {
          final sort = await LedgerSheet.show<String>(
            context,
            title: 'Sort files',
            builder: (sheet) => [
              LedgerMenu<String>(
                value: order,
                onChanged: (sort) => Navigator.pop(sheet, sort),
                semanticLabel: 'Sort order',
                items: [
                  for (final sort in ['Name', 'Date'])
                    LedgerMenuItem(value: sort, label: sort),
                ],
              ),
            ],
          );
          if (mounted && sort != null) setState(() => order = sort);
        },
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
