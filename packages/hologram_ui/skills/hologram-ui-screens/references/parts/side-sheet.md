# Side sheet: `showHologramSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showHologramBottomSheet`](bottom-sheet.md) on a phone.
- [`HologramSplitView`](resizable-panels.md) for two views that are always open.
- [`showHologramDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHologramSideSheet<T>(…)` gives `Future<T?>`: Opens a `HologramSideSheet` of `builder`'s content at the window's `edge`, `width` wide, over the dialog's scrim.

- `required BuildContext context`: Where it opens.
- `required WidgetBuilder builder`: Builds what the sheet holds.
- `Widget? title`: Its title, over what it holds.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys at its foot.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides in from: the end by default, mirrored right to left.
- `double width = 380`: Its width.
- `bool barrierDismissible = true`

Used with it: [`HologramButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => HologramButton(
    onPressed: () => showHologramSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
