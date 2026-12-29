# Side sheet: `showNeumorphicSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`NeumorphicBottomSheet`](bottom-sheet.md) on a phone.
- [`NeumorphicResizable`](resizable-panels.md) for two views that are always open.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNeumorphicSheet<T>(context, …)` gives `Future<T?>`: Opens a `NeumorphicSheet` from `builder` on the page's `edge`, `width` wide (never wider than leaves 56 of the page showing).

- `BuildContext context`
- `required Widget Function(BuildContext, void Function()) builder`: Builds the sheet and receives a callback that closes it.
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 380`
- `bool useRootNavigator = true`

Used with it: [`NeumorphicButton`](button.md), [`NeumorphicSheet`](over-the-page.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    child: Text('File details'),
    onPressed: () => showNeumorphicSheet<void>(
      context,
      builder: (_, close) => NeumorphicSheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
