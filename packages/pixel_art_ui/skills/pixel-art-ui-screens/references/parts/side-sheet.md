# Side sheet: `showPixelSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showPixelBottomSheet`](bottom-sheet.md) on a phone.
- [`PixelSplitView`](resizable-panels.md) for two views that are always open.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelSideSheet<T>(…)` gives `Future<T?>`: Shows a `PixelSideSheet` holding `builder`'s content at `edge` over a dithered scrim, sliding in four frames (at once under Reduce Motion), `width` art pixels wide (less on a narrow screen).

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel, beside its close key.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys along the panel's foot, the main one last.
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end (`PixelSheetEdge`).
- `int width = 180`: Requested width of the open panel, in art pixels.
- `bool barrierDismissible = true`

Used with it: [`PixelButton`](button.md), [`PixelText`](drawn-in-pixels.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const PixelText('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
