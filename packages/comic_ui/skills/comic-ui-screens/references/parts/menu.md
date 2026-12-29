# Menu: `ComicMenuAnchor`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`ComicSelect`](select.md) for an answer in a form.
- [`showComicActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`ComicPopover`](popover.md) for a note or a control of another kind.

## How it is made

`ComicMenuAnchor<T>(…)`

- `required List<ComicMenuItem<T>> items`: Typed values and visible names. `selected` marks the one in force.
- `required Widget Function(BuildContext, void Function()) builder`: Builds the trigger around the supplied open callback.
- `ValueChanged<T>? onSelected`: Receives the chosen sort order.
- `bool matchAnchorWidth = false`: Matches the panel to the trigger width.

## Its pieces

`ComicMenuItem<T>(value, label, …)`

- `T value`: The value returned to the caller.
- `String label`: Its visible and spoken name.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `Widget? icon`: An optional leading glyph.
- `bool enabled = true`: Whether it can be selected.
- `bool selected = false`: Whether it is the current option.

Used with it: [`ComicButton`](button.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicMenuAnchor<String>(
        items: [
          for (final sort in ['Name', 'Date'])
            ComicMenuItem(sort, sort, selected: order == sort),
        ],
        builder: (_, open) =>
            ComicButton(onPressed: open, child: Text('Sort files')),
        onSelected: (sort) => setState(() => order = sort),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}
```
