# Menu: `CivicMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`CivicSelect`](select.md) for an answer in a form.
- [`showCivicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`CivicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`CivicMenu<T>(…)`

- `required List<CivicMenuItem<T>> items`: The choices, each with the value it returns and its text. `checked` marks the one in force.
- `required ValueChanged<T> onSelected`: Receives the value chosen.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the menu, given the menu’s anchor.
- `String? semanticLabel`: Names the list of choices.
- `MenuController? controller`: Opens and closes it from outside; null: its own.
- `ValueChanged<bool>? onOpenChanged`: Told when it opens (true) and closes (false).
- `RawPopoverAlign align = RawPopoverAlign.start`: Which edge of the button the menu lines up with.

## Its pieces

`CivicMenuItem<T>(…)`

- `required T value`: What `CivicMenu.onSelected` is told when it is chosen.
- `required String label`: What it does, in words.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before `label`; the text always say it.
- `bool? checked`: Whether it is the choice in force: its words bold, with a tick at the row's end, and a screen reader says so.
- `String? trailing`: Quieter words at its end: a shortcut ("Ctrl P"), a count.
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Withdraw): its text in the error colour.
- `bool enabled = true`: Whether it can be chosen.
- `bool startsGroup = false`: Whether a hairline stands over it, starting a group.

Used with it: [`CivicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:civic_ui/civic_ui.dart';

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
    spacing: 16,
    children: [
      CivicMenu<String>(
        semanticLabel: 'Sort order',
        items: [
          for (final sort in ['Name', 'Date'])
            CivicMenuItem(value: sort, label: sort, checked: order == sort),
        ],
        onSelected: (next) => setState(() => order = next),
        builder: (context, anchor) => CivicButton.secondary(
          expand: false,
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      Text('Sort order: $order'),
    ],
  );
}
```
