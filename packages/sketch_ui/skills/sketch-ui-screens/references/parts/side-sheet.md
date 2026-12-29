# Side sheet: `showSketchSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showSketchBottomSheet`](bottom-sheet.md) on a phone.
- [`SketchSplitView`](resizable-panels.md) for two views that are always open.
- [`SketchDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showSketchSideSheet<T>(…)` gives `Future<T?>`: Slides a tall sheet of paper in from the window's `edge` (its end by default), a pencil line down its inner edge, its `title` in the hand and a close key at its top, `builder`'s content under them and `footer` keys at its foot.

- `required BuildContext context`: The context the sheet opens over.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `List<Widget> footer = const []`: Keys along the panel’s foot, the main one last.
- `SketchSheetEdge edge = SketchSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 400`: Requested width of the open panel.

Used with it: [`SketchButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => SketchButton(
    onPressed: () => showSketchSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
