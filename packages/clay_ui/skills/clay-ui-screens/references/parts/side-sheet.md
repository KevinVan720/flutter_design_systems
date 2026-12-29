# Side sheet: `showClaySideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showClayBottomSheet`](bottom-sheet.md) on a phone.
- [`ClaySplitView`](resizable-panels.md) for two views that are always open.
- [`ClayDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showClaySideSheet<T>(…)` gives `Future<T?>`: Shows a Clay side sheet: a tall slab of clay floating in from the window's `edge` (its end by default), its `title` and a close ball at its top, `builder`'s content under them and `footerBuilder`'s keys at its foot.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `String? title`: Heading at the top of the panel.
- `WidgetBuilder? footerBuilder`
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 400`: Requested width of the open panel.

Used with it: [`ClayButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:clay_ui/clay_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ClayButton(
    child: Text('File details'),
    onPressed: () => showClaySideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
