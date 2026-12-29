# Menu: `HyperMenu`

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [`HyperSelect`](select.md) for an answer in a form.
- [`showHyperActionSheet`](action-sheet.md) for the commands on one item on a phone.
- [`HyperPopover`](popover.md) for a note or a control of another kind.

## How it is made

`HyperMenu(…)`

- `required List<RawMenuEntry> entries`: The items. Each `HyperMenuEntry` has a label and `onPressed`, and can have an icon, a shortcut or `children` for a submenu. `checked` marks the one in force.
- `required Widget Function(BuildContext, RawOverlayAnchor) builder`: Builds the button that opens the menu. It is given a `RawOverlayAnchor` to open and close the menu with.
- `RawPopoverAlign align = RawPopoverAlign.end`: Which edge the menu shares with what opens it: the end, as at a button at a bar's end, or the start, as at a button with words.
- `String? semanticLabel`: The name of the menu, for a screen reader.

Used with it: [`HyperBackdrop`](page.md), [`HyperButton`](button.md), [`HyperScene`](page.md).

## Choose a sort order

Open Sort files and choose Date. The current order appears below the trigger. Open the menu again: it marks Date as the order in force. Choose Name to switch back.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';
  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HyperMenu(
          semanticLabel: 'Sort files',
          entries: [
            for (final sort in ['Name', 'Date'])
              HyperMenuEntry(
                label: sort,
                checked: order == sort,
                onPressed: () => setState(() => order = sort),
              ),
          ],
          builder: (_, anchor) => HyperButton(
            onPressed: anchor.toggle,
            child: const Text('Sort files'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Sort order: $order'),
      ],
    ),
  );
}
```
