# Side sheet: `showLacquerSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showLacquerBottomSheet`](bottom-sheet.md) on a phone.
- [`LacquerSplitView`](resizable-panels.md) for two views that are always open.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showLacquerSideSheet<T>(…)` gives `Future<T?>`: Shows a Lacquer side sheet: a tall lacquer panel sliding in from the window's `edge` (its end by default), strung with brass along its inner edge, its `title` and a close button at its top, `builder`'s content under them and `footer` buttons at its foot.

- `required BuildContext context`: The context the sheet opens over.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `List<Widget> footer = const []`: Keys along the panel’s foot, the main one last.
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 400`: Requested width of the open panel.

Used with it: [`LacquerButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton(
    onPressed: () => showLacquerSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
