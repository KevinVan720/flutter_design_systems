# Side sheet: `showStudioSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showStudioBottomSheet`](bottom-sheet.md) on a phone.
- [`StudioSplitView`](resizable-panels.md) for two views that are always open.
- [`StudioDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStudioSideSheet<T>(…)` gives `Future<T?>`: Slides a panel in from the end (or the start, with `fromStart`) over a dimmed page: its `title` engraved at its top beside a close key, what `builder` makes under it.

- `required BuildContext context`
- `required String title`: Heading at the top of the panel.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `double width = 380`: Requested width of the open panel.
- `bool fromStart = false`: Opens from the reading start edge.

Used with it: [`StudioButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:studio_ui/studio_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => StudioButton(
    Text('File details'),
    onPressed: () => showStudioSideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
