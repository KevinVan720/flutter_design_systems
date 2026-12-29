# Menu: `PixelMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`PixelSelect`](select.md) for an answer in a form.
- [`showPixelActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`PixelPopover`](popover.md) for a note or a control of another kind.

## How it is made

`PixelMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, `PixelMenuEntry`s: a label and what a press runs (with none, the row is off), with a shortcut, a leading glyph, a check or the danger colour; `PixelMenuEntry.divider()` between groups. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Draws the key that opens it; the key calls the anchor's `toggle`.
- `String? semanticLabel`: What a screen reader calls the menu.
- `RawPopoverAlign align = RawPopoverAlign.start`: Which edge of the key it keeps to: the end for one at the end of a page.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PixelMenuEntry(
              label: sort,
              checked: order == sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PixelButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const PixelGapY(6),
      PixelText('Sort order: $order'),
    ],
  );
}
```
