# Side sheet: `showGlossSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showGlossSheet`](bottom-sheet.md) on a phone.
- [`GlossSplitView`](resizable-panels.md) for two views that are always open.
- [`GlossDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showGlossSideSheet<T>(…)` gives `Future<T?>`: Shows a side sheet `builder` fills: a porcelain panel the page's height sliding in from the reading end (or `edge`), rounded on its inner side, its `title` and a close bead at the top.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `WidgetBuilder? footerBuilder`
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 380`: Requested width of the open panel.

Used with it: [`GlossButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => GlossButton(
    child: Text('File details'),
    onPressed: () => showGlossSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
